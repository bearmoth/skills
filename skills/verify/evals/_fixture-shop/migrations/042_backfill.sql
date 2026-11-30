-- Migration42: backfill
UPDATE orders SET status = trim(status);
