CREATE TABLE ss12_lt7.products
(
    product_id SERIAL PRIMARY KEY,
    name       VARCHAR(50)    NOT NULL,
    price      NUMERIC(10, 2) NOT NULL,
    stock      INT            NOT NULL
);

CREATE TABLE ss12_lt7.orders
(
    order_id     SERIAL PRIMARY KEY,
    product_id   INT REFERENCES ss12_lt7.products (product_id),
    quantity     INT            NOT NULL,
    total_amount NUMERIC(10, 2) NOT NULL
);


CREATE TABLE ss12_lt7.order_log
(
    log_id      SERIAL PRIMARY KEY,
    order_id    INT,
    action_time TIMESTAMP
);

create or replace procedure ss12_lt7.place_order(
    p_id int,
    p_quantity int
)
    language plpgsql
as
$$
declare
    v_stock    int;
    v_price    numeric(10, 2);
    v_order_id int;
    v_total    numeric(10, 2);
begin
    begin
        select stock, price into v_stock, v_price from ss12_lt7.products where product_id = p_id;
        if p_quantity > v_stock then
            raise exception 'Không đủ hàng';
        end if;
        v_total := p_quantity + v_price;
        insert into ss12_lt7.orders (product_id, quantity, total_amount)
        values (p_id, p_quantity, v_total);

        update ss12_lt7.products
        set stock = stock - p_quantity
        where product_id = p_id;

        insert into ss12_lt7.order_log (order_id, action_time)
        values (v_order_id, now());
    exception
        when others then
            rollback ;
    end;
end;
$$;

CALL ss12_lt7.place_order(1, 2);
CALL ss12_lt7.place_order(1, 10);