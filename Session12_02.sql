create table products (
	product_id serial primary key,
	name varchar(50),
	stock int
);

create table sales (
	sale_id serial primary key,
	product_id int references products(product_id),
	quantity int
);

insert into products(name, stock) values
('Laptop', 10),
('Mouse', 50),
('Keyboard', 20);

create or replace function fn_check_stock_before_sale()
returns trigger
language plpgsql
as $$
declare
    v_stock int;
begin
    -- Lấy tồn kho hiện tại
    select stock into v_stock from products
    where product_id = new.product_id;

    -- Kiểm tra sản phẩm tồn tại
    if not found then raise exception 'Sản phẩm id = % không tồn tại', new.product_id;
    end if;

    -- Kiểm tra đủ tồn kho
    if new.quantity > v_stock then 
	raise exception 'Không đủ tồn kho. Tồn kho hiện tại = %, số lượng bán = %', v_stock, new.quantity;
    end if;
    -- Nếu hợp lệ → cho phép INSERT
    return new;
end;
$$;

create trigger trg_before_insert_sales
before insert on sales
for each row
execute function fn_check_stock_before_sale();

-- Thử insert hợp lệ
insert into sales(product_id, quantity)
values (1, 5);

-- Thử insert không hợp lệ
insert into sales(product_id, quantity)
values (1, 20);

