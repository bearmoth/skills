export function sync() { return fetchOrders(); }
export function fetchOrders() { return paymentsApi.get("/orders"); }
