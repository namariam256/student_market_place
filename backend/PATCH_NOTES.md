# Backend changes needed by the Flutter app

Your current `main.py` has no login, stores passwords as plain text and has no
protected endpoints. The capstone requires all three, so the app expects the
endpoints in `auth.py` and `app_routes.py`. Your existing `main.py` is **not** replaced.

## Steps (inside `Student_marketplace`, venv active)

1. `pip install bcrypt PyJWT`
2. Run `schema_changes.sql` in MySQL (adds columns; read the comment about old test students).
3. Copy `auth.py` and `app_routes.py` next to `main.py`.
4. In `main.py`, directly after `app = FastAPI(...)`, add:

   ```python
   import app_routes
   app_routes.install(app)
   ```

5. Delete the old unprotected routes from `main.py` (they are now redundant and some are unsafe):
   `GET /students`, `POST /students` (stores plain-text passwords), and the old
   `/products`, `/categories`, `/orders`, `/order-items` handlers.
   Keep `GET /` and `GET /health` - the app's "Save & test connection" uses `/health`.
6. Optional but recommended: `set JWT_SECRET=some-long-random-text` before starting the server (PowerShell: `$env:JWT_SECRET="..."`).
7. Start: `uvicorn main:app --host 0.0.0.0 --reload` (`--host 0.0.0.0` lets a physical phone reach it).

## Endpoint table (copy into your design document)

| Method | Path | Auth | Purpose | Request body | Success |
|---|---|---|---|---|---|
| POST | /auth/register | no | Create account (bcrypt hash) | name, email, phone_number, password | 201 user |
| POST | /auth/login | no | Log in | email, password | 200 access_token + user |
| GET | /auth/me | token | Current user | - | 200 user |
| GET | /categories | token | List categories | - | 200 list |
| GET | /products | token | List listings (?search=, ?category_id=) | - | 200 list |
| GET | /products/{id} | token | One listing | - | 200 / 404 |
| POST | /products | token | Create listing (seller = token user) | name, price, category_id, item_condition, location, description, image_url | 201 |
| PUT | /products/{id} | token, owner | Edit listing | same as POST | 200 / 403 / 404 |
| DELETE | /products/{id} | token, owner | Delete listing | - | 200 / 403 / 404 |
| GET | /orders/mine | token | My orders with items | - | 200 list |
| POST | /orders/checkout | token | Create order + items | items[{product_id, quantity}], meeting_point, phone, note | 201 order |
| PUT | /orders/{id} | token, owner | Edit pending order | meeting_point, phone, note | 200 |
| DELETE | /orders/{id} | token, owner | Cancel pending order | - | 200 |

Status codes: 400 invalid input, 401 missing/invalid token, 403 not the owner, 404 not found.

## Keep your ERD in sync

The PDF says the database must match the ERD exactly. After running `schema_changes.sql`, update the ERD and data dictionary with:
`product.item_condition, location, description, image_url` and
`orders.status, meeting_point, phone, note`.
