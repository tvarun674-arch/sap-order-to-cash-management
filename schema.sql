create table if not exists cases(id integer primary key,
quantity integer not null check(quantity>=0),
available integer not null check(available>=0),
price integer not null check(price>=0),
credit_limit integer not null check(credit_limit>=0),
paid integer not null check(paid>=0),
days_past_due integer not null check(days_past_due>=0));
create table if not exists changes(stamp text, case_id int, action text, payload text);
create trigger if not exists log_insert after insert on cases
begin
  insert into changes values(datetime('now'),new.id,'insert',json_array(new.quantity,new.available,new.price,new.credit_limit,new.paid,new.days_past_due));
end;
create trigger if not exists log_update after update on cases
begin
  insert into changes values(datetime('now'),new.id,'update',json_array(new.quantity,new.available,new.price,new.credit_limit,new.paid,new.days_past_due));
end;
create view if not exists report as
with sales as (select *,quantity*price gross from cases)
select *,case when gross>credit_limit then 'Credit hold' when quantity>available then 'Backorder' when paid>gross then 'Refund' when paid=gross then 'Cleared' when days_past_due>0 then 'Overdue' else 'Open' end status,
case when gross<=credit_limit and quantity<=available then gross-paid end outstanding,
max(0,quantity-available) shortage from sales;
