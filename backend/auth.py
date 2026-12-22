"""Registration, login (JWT) and the `get_current_user` dependency.

Passwords are hashed with bcrypt. Protected endpoints answer 401 when the
token is missing or invalid.
"""
import os
from dotenv import load_dotenv
from datetime import datetime, timedelta, timezone

load_dotenv()

import bcrypt
import jwt
import mysql.connector
from fastapi import APIRouter, Depends, HTTPException
from fastapi.security import HTTPAuthorizationCredentials, HTTPBearer
from pydantic import BaseModel, Field

from database import get_connection

SECRET_KEY = os.getenv("SECRET_KEY")

if not SECRET_KEY:
    raise RuntimeError("SECRET_KEY is missing. Check your backend .env file.")

if len(SECRET_KEY) < 32:
    raise RuntimeError("SECRET_KEY must contain at least 32 characters.")

ALGORITHM = "HS256"
TOKEN_HOURS = 24

bearer = HTTPBearer(auto_error=False)
router = APIRouter(prefix="/auth", tags=["auth"])

EMAIL_PATTERN = r"^[^@\s]+@[^@\s]+\.[^@\s]+$"


class RegisterIn(BaseModel):
    name: str = Field(min_length=2, max_length=100)
    email: str = Field(pattern=EMAIL_PATTERN, max_length=120)
    phone_number: str = Field(min_length=7, max_length=20)
    password: str = Field(min_length=8, max_length=72)


class LoginIn(BaseModel):
    email: str
    password: str


def hash_password(password: str) -> str:
    return bcrypt.hashpw(password.encode("utf-8"), bcrypt.gensalt()).decode("utf-8")


def verify_password(password: str, hashed: str) -> bool:
    try:
        return bcrypt.checkpw(password.encode("utf-8"), hashed.encode("utf-8"))
    except ValueError:  # e.g. an old plain-text password in the table
        return False


def create_token(student_id: int) -> str:
    payload = {
        "sub": str(student_id),
        "exp": datetime.now(timezone.utc) + timedelta(hours=TOKEN_HOURS),
    }
    return jwt.encode(payload, SECRET_KEY, algorithm=ALGORITHM)


def _public(row: dict) -> dict:
    return {
        "student_id": row["student_id"],
        "name": row["name"],
        "email": row["email"],
        "phone_number": row["phone_number"],
    }


def get_current_user(credentials: HTTPAuthorizationCredentials = Depends(bearer)) -> dict:
    unauthorized = HTTPException(
        status_code=401,
        detail="Not authenticated",
        headers={"WWW-Authenticate": "Bearer"},
    )
    if credentials is None:
        raise unauthorized
    try:
        data = jwt.decode(credentials.credentials, SECRET_KEY, algorithms=[ALGORITHM])
        student_id = int(data["sub"])
    except (jwt.PyJWTError, KeyError, ValueError):
        raise unauthorized

    conn = get_connection()
    cur = conn.cursor(dictionary=True)
    try:
        cur.execute(
            "SELECT student_id, name, email, phone_number FROM student WHERE student_id = %s",
            (student_id,),
        )
        row = cur.fetchone()
    finally:
        cur.close()
        conn.close()
    if row is None:
        raise unauthorized
    return row


@router.post("/register", status_code=201)
def register(body: RegisterIn):
    conn = get_connection()
    cur = conn.cursor(dictionary=True)
    try:
        email = body.email.strip().lower()
        cur.execute("SELECT student_id FROM student WHERE email = %s", (email,))
        if cur.fetchone():
            raise HTTPException(status_code=400, detail="That email is already registered")
        cur.execute(
            "INSERT INTO student (name, email, phone_number, password) VALUES (%s, %s, %s, %s)",
            (body.name.strip(), email, body.phone_number.strip(), hash_password(body.password)),
        )
        conn.commit()
        return {
            "student_id": cur.lastrowid,
            "name": body.name.strip(),
            "email": email,
            "phone_number": body.phone_number.strip(),
        }
    except mysql.connector.IntegrityError:
        conn.rollback()
        raise HTTPException(status_code=400, detail="That email is already registered")
    except Exception:
        conn.rollback()
        raise
    finally:
        cur.close()
        conn.close()


@router.post("/login")
def login(body: LoginIn):
    conn = get_connection()
    cur = conn.cursor(dictionary=True)
    try:
        cur.execute(
            "SELECT student_id, name, email, phone_number, password FROM student WHERE email = %s",
            (body.email.strip().lower(),),
        )
        row = cur.fetchone()
    finally:
        cur.close()
        conn.close()
    if row is None or not verify_password(body.password, row["password"]):
        raise HTTPException(status_code=401, detail="Incorrect email or password")
    return {
        "access_token": create_token(row["student_id"]),
        "token_type": "bearer",
        "user": _public(row),
    }


@router.get("/me")
def me(user: dict = Depends(get_current_user)):
    return user
