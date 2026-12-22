"""Protected marketplace endpoints used by the Flutter app.

Everything here needs a valid token (401 otherwise), returns 400 for invalid
input, 404 when something does not exist and 403 when it belongs to someone else.
"""
from datetime import date
from typing import List, Optional

import mysql.connector
from fastapi import APIRouter, Depends, HTTPException
from fastapi.exceptions import RequestValidationError
from fastapi.responses import JSONResponse
from pydantic import BaseModel, Field

import auth
from auth import get_current_user
from database import get_connection

router = APIRouter(tags=["marketplace"])

PRODUCT_SELECT = """
    SELECT p.product_id, p.name, p.price, p.category_id, c.category_name,
           p.seller_id, s.name AS seller_name,
           p.item_condition, p.location, p.description, p.image_url
    FROM product p
    LEFT JOIN category c ON c.category_id = p.category_id
    LEFT JOIN student  s ON s.student_id  = p.seller_id
"""


def _rows(sql: str, params=()):
    conn = get_connection()
    cur = conn.cursor(dictionary=True)
    try:
        cur.execute(sql, params)
        return cur.fetchall()
    finally:
        cur.close()
        conn.close()


def _one(sql: str, params=()):
    rows = _rows(sql, params)
    return rows[0] if rows else None


# ---------------------------------------------------------------- categories
@router.get("/categories")
def list_categories(user: dict = Depends(get_current_user)):
    return _rows("SELECT category_id, category_name FROM category ORDER BY category_id")


# ------------------------------------------------------------------ products
class ProductIn(BaseModel):
    name: str = Field(min_length=2, max_length=120)
    price: float = Field(gt=0)
    category_id: int
    item_condition: str = Field("Used", max_length=30)
    location: str = Field("Campus", max_length=100)
    description: str = Field("", max_length=2000)
    image_url: Optional[str] = Field(None, max_length=500)


@router.get("/products")
def list_products(
    search: Optional[str] = None,
    category_id: Optional[int] = None,
    user: dict = Depends(get_current_user),
):
    sql = PRODUCT_SELECT + " WHERE 1 = 1"
    params: list = []
    if search:
        sql += " AND p.name LIKE %s"
        params.append(f"%{search}%")
    if category_id is not None:
        sql += " AND p.category_id = %s"
        params.append(category_id)
    sql += " ORDER BY p.product_id DESC"
    return _rows(sql, params)


@router.get("/products/{product_id}")
def get_product(product_id: int, user: dict = Depends(get_current_user)):
    row = _one(PRODUCT_SELECT + " WHERE p.product_id = %s", (product_id,))
    if row is None:
        raise HTTPException(status_code=404, detail="Product not found")
    return row


@router.post("/products", status_code=201)
def create_product(body: ProductIn, user: dict = Depends(get_current_user)):
    if _one("SELECT category_id FROM category WHERE category_id = %s", (body.category_id,)) is None:
        raise HTTPException(status_code=400, detail="Unknown category")
    conn = get_connection()
    cur = conn.cursor()
    try:
        cur.execute(
            """INSERT INTO product
               (name, category_id, price, seller_id, item_condition, location, description, image_url)
               VALUES (%s, %s, %s, %s, %s, %s, %s, %s)""",
            (body.name.strip(), body.category_id, body.price, user["student_id"],
             body.item_condition, body.location.strip() or "Campus",
             body.description.strip(), body.image_url),
        )
        conn.commit()
        new_id = cur.lastrowid
    except Exception:
        conn.rollback()
        raise
    finally:
        cur.close()
        conn.close()
    return _one(PRODUCT_SELECT + " WHERE p.product_id = %s", (new_id,))


def _check_owner(product_id: int, user: dict) -> None:
    row = _one("SELECT seller_id FROM product WHERE product_id = %s", (product_id,))
    if row is None:
        raise HTTPException(status_code=404, detail="Product not found")
    if row["seller_id"] != user["student_id"]:
        raise HTTPException(status_code=403, detail="You can only change your own listings")


@router.put("/products/{product_id}")
def update_product(product_id: int, body: ProductIn, user: dict = Depends(get_current_user)):
    _check_owner(product_id, user)
    if _one("SELECT category_id FROM category WHERE category_id = %s", (body.category_id,)) is None:
        raise HTTPException(status_code=400, detail="Unknown category")
    conn = get_connection()
    cur = conn.cursor()
    try:
        cur.execute(
            """UPDATE product SET name=%s, category_id=%s, price=%s, item_condition=%s,
               location=%s, description=%s, image_url=%s WHERE product_id=%s""",
            (body.name.strip(), body.category_id, body.price, body.item_condition,
             body.location.strip() or "Campus", body.description.strip(),
             body.image_url, product_id),
        )
        conn.commit()
    except Exception:
        conn.rollback()
        raise
    finally:
        cur.close()
        conn.close()
    return _one(PRODUCT_SELECT + " WHERE p.product_id = %s", (product_id,))


@router.delete("/products/{product_id}")
def delete_product(product_id: int, user: dict = Depends(get_current_user)):
    _check_owner(product_id, user)
    conn = get_connection()
    cur = conn.cursor()
    try:
        cur.execute("DELETE FROM product WHERE product_id = %s", (product_id,))
        conn.commit()
    except mysql.connector.IntegrityError:
        conn.rollback()
        raise HTTPException(
            status_code=400,
            detail="This listing is part of an order and cannot be deleted",
        )
    except Exception:
        conn.rollback()
        raise
    finally:
        cur.close()
        conn.close()
    return {"message": "Product deleted successfully"}


# -------------------------------------------------------------------- orders
class OrderItemIn(BaseModel):
    product_id: int
    quantity: int = Field(ge=1, le=50)


class CheckoutIn(BaseModel):
    items: List[OrderItemIn] = Field(min_length=1)
    meeting_point: str = Field(min_length=2, max_length=150)
    phone: str = Field(min_length=7, max_length=30)
    note: Optional[str] = Field(None, max_length=255)


def _load_orders(buyer_id: int, order_id: Optional[int] = None) -> list:
    sql = ("SELECT order_id, order_date, total_amount, status, meeting_point, phone, note "
           "FROM orders WHERE buyers_id = %s")
    params: list = [buyer_id]
    if order_id is not None:
        sql += " AND order_id = %s"
        params.append(order_id)
    sql += " ORDER BY order_id DESC"
    orders = _rows(sql, params)
    if not orders:
        return []
    ids = [o["order_id"] for o in orders]
    marks = ",".join(["%s"] * len(ids))
    items = _rows(
        f"""SELECT oi.order_id, oi.product_id, oi.quantity, oi.unit_price, p.name, p.image_url
            FROM order_items oi LEFT JOIN product p ON p.product_id = oi.product_id
            WHERE oi.order_id IN ({marks})""",
        ids,
    )
    by_order: dict = {i: [] for i in ids}
    for it in items:
        by_order[it["order_id"]].append(it)
    for o in orders:
        o["items"] = by_order[o["order_id"]]
    return orders


@router.get("/orders/mine")
def my_orders(user: dict = Depends(get_current_user)):
    return _load_orders(user["student_id"])


@router.post("/orders/checkout", status_code=201)
def checkout(body: CheckoutIn, user: dict = Depends(get_current_user)):
    conn = get_connection()
    cur = conn.cursor(dictionary=True)
    try:
        total = 0
        lines = []
        for it in body.items:
            cur.execute(
                "SELECT product_id, price, seller_id FROM product WHERE product_id = %s",
                (it.product_id,),
            )
            p = cur.fetchone()
            if p is None:
                raise HTTPException(status_code=404, detail=f"Product {it.product_id} not found")
            if p["seller_id"] == user["student_id"]:
                raise HTTPException(status_code=400, detail="You cannot order your own listing")
            total += p["price"] * it.quantity
            lines.append((it, p["price"]))

        cur.execute(
            """INSERT INTO orders
               (buyers_id, order_date, total_amount, status, meeting_point, phone, note)
               VALUES (%s, %s, %s, 'Pending confirmation', %s, %s, %s)""",
            (user["student_id"], date.today().isoformat(), total,
             body.meeting_point.strip(), body.phone.strip(), body.note),
        )
        order_id = cur.lastrowid
        for it, price in lines:
            cur.execute(
                """INSERT INTO order_items (order_id, product_id, quantity, unit_price)
                   VALUES (%s, %s, %s, %s)""",
                (order_id, it.product_id, it.quantity, price),
            )
        conn.commit()
    except Exception:
        conn.rollback()
        raise
    finally:
        cur.close()
        conn.close()
    return _load_orders(user["student_id"], order_id)[0]


class OrderUpdate(BaseModel):
    meeting_point: str = Field(min_length=2, max_length=150)
    phone: str = Field(min_length=7, max_length=30)
    note: Optional[str] = Field(None, max_length=255)


def _own_pending_order(order_id: int, user: dict) -> None:
    row = _one("SELECT buyers_id, status FROM orders WHERE order_id = %s", (order_id,))
    if row is None:
        raise HTTPException(status_code=404, detail="Order not found")
    if row["buyers_id"] != user["student_id"]:
        raise HTTPException(status_code=403, detail="You can only change your own orders")
    if not str(row["status"]).lower().startswith("pending"):
        raise HTTPException(status_code=400, detail="Only pending orders can be changed")


@router.put("/orders/{order_id}")
def update_order(order_id: int, body: OrderUpdate, user: dict = Depends(get_current_user)):
    _own_pending_order(order_id, user)
    conn = get_connection()
    cur = conn.cursor()
    try:
        cur.execute(
            "UPDATE orders SET meeting_point=%s, phone=%s, note=%s WHERE order_id=%s",
            (body.meeting_point.strip(), body.phone.strip(), body.note, order_id),
        )
        conn.commit()
    except Exception:
        conn.rollback()
        raise
    finally:
        cur.close()
        conn.close()
    return _load_orders(user["student_id"], order_id)[0]


@router.delete("/orders/{order_id}")
def cancel_order(order_id: int, user: dict = Depends(get_current_user)):
    _own_pending_order(order_id, user)
    conn = get_connection()
    cur = conn.cursor()
    try:
        cur.execute("DELETE FROM order_items WHERE order_id = %s", (order_id,))
        cur.execute("DELETE FROM orders WHERE order_id = %s", (order_id,))
        conn.commit()
    except Exception:
        conn.rollback()
        raise
    finally:
        cur.close()
        conn.close()
    return {"message": "Order cancelled"}


# ------------------------------------------------------------------- install
def install(app) -> None:
    """Call once from main.py right after `app = FastAPI(...)`."""

    @app.exception_handler(RequestValidationError)
    async def validation_handler(request, exc: RequestValidationError):
        parts = []
        for e in exc.errors():
            where = ".".join(str(x) for x in e.get("loc", []) if x not in ("body", "query", "path"))
            parts.append(f"{where}: {e.get('msg', 'invalid')}" if where else str(e.get("msg", "invalid")))
        return JSONResponse(status_code=400, content={"detail": "; ".join(parts) or "Invalid input"})

    # These are included first so they win over any older routes with the same path.
    app.include_router(auth.router)
    app.include_router(router)
