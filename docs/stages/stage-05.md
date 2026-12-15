# Stage 5: production, orders, delivery
- Producers make goods at a rate into a capped output queue.
- Dispatcher: free caravan loads from the nearest stocked producer for a consumer still in need, only if a path exists.
- Order progress shown beside consumers (bar or number).
- Signals `goods_delivered`, `order_progress`.

Accept: in the test level one road leads to deliveries and the order count rises.
