-- Task 1
create function A()
returns trigger
language plpgsql as $$
begin
	New.seat_no = upper(btrim(new.seat_no));
	if new.seat_no is null or new.seat_no = '' then
	raise exception 'Пустая строка';
	end if;
	return new;
end;
$$;

create trigger Trig
before insert or update on seats
for each row
execute function A();

-- Task 2 
create function B()
returns trigger
language plpgsql as $$
begin
	if old.price > 0 and new.price > old.price * 1.2 then 
	raise exception 'Error! New price is more than 20%% of old price';
	end if;
	return new;
end;
$$;

create trigger Trig2
before update of price on segments
for each row
execute function B();

--Tsk 3

create or replace function C()
returns trigger
language plpgsql as $$
begin
	if old.status in ('Arrived', 'Canceled') and new.status is distinct from old.status then 
	raise exception 'Не могу поменять отмененный или уже завершившийся рейс: %', old.flight_id;
	end if;
	
	return new;
	
end; $$;

create or replace trigger Trig3
before update of status on flights
for each row execute function C();

--4 

create or replace function D()
returns trigger 
language plpgsql as $$
begin 
	raise notice 'Ticket no. - % \nFlight id - % \nOld price - % \nNew price - %', old.ticket_no, old.flight_id, old.price, new.price;
	return new;
end;
$$;

create or replace trigger Trigger4
after update of price on segments
for each row
when (old.price is distinct from new.price)
execute function D();

--5

create or replace function E()
returns trigger 
language plpgsql as $$
begin
	if old.boarding_time is not null then
	raise exception 'посадка уже зарегистрирована %', old.ticket_no;
    end if;
	return old;
end;
$$;
    
create trigger Trigger5
before delete on boarding_passes
for each row
execute function E();

--6

create or replace function F()
returns trigger
language plpgsql as $$
begin
	update bookings b
	set total_amount= total_amount + (new.price - old.price)
	from tickets t
	where t.ticket_no = new.ticket_no and b.book_ref = t.book_ref;
return null;
end; $$;

create trigger Trigger6
after update of price on segments
for each row
execute function F();





