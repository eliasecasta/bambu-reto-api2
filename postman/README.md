Collection and environment to test Orders API with Postman

- Import `postman/Bambu Reto API - Orders.postman_collection.json` into Postman.
- Import `postman/Local.postman_environment.json` as an environment (sets `baseUrl`).
- Start Rails server locally: `rails s` (default http://localhost:3000).
- Use the `Local` environment and run the `GET Orders` and `POST Create Order` requests.

Notes:
- `unit_price_cents` uses integer cents to avoid rounding issues.
- The POST request body in the collection is an example; adjust `customer_id` to a valid id from your DB.
