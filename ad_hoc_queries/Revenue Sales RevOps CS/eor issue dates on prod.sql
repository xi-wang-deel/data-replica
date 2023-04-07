with input as (
    select inv.id, case c.timezone
            when 'Europe/Saratov' then 'Etc/GMT-4'
            when 'Africa/Casablanca' then 'Etc/GMT-1'
            when 'Europe/Saratov' then 'Etc/GMT-4'
            when 'Asia/Atyrau' then 'Etc/GMT-5'
            when 'Asia/Qostanay' then 'Etc/GMT-6'
            when 'Asia/Yangon' then 'Asia/Rangoon'
            when 'Asia/Famagusta' then 'Asia/Nicosia'
            when 'America/Nuuk' then 'America/Godthab'
            when 'America/Punta_Arenas' then 'America/Santiago'
            else c.timezone
        end as contract_timezone, issued_at
    from invoice inv
    join contract c on c.id = inv.contract_id
    where to_char(inv.issued_at, 'YYYY-MM-DD') = to_char(date_trunc('month', now()+interval '1 month')-interval '1 day', 'YYYY-MM-DD')
    and c.contract_type = 'eor'
    and inv.status in ('pending', 'preprocessing', 'processing', 'paid', 'open')
    and inv.type not in ('EOR_DEPOSIT', 'CREDIT_NOTE')
    and c.deleted_at is null
    and inv.deleted_at is null
    group by 1,2
    order by 1,2
)
select id, issued_at, (issued_at AT TIME ZONE contract_timezone) converted_issued_at
from input
where to_char((issued_at AT TIME ZONE contract_timezone), 'YYYY-MM-DD') = to_char(date_trunc('month', now()+interval '1 month'), 'YYYY-MM-DD');

with input as (
    select inv.id, case c.timezone
            when 'Europe/Saratov' then 'Etc/GMT-4'
            when 'Africa/Casablanca' then 'Etc/GMT-1'
            when 'Europe/Saratov' then 'Etc/GMT-4'
            when 'Asia/Atyrau' then 'Etc/GMT-5'
            when 'Asia/Qostanay' then 'Etc/GMT-6'
            when 'Asia/Yangon' then 'Asia/Rangoon'
            when 'Asia/Famagusta' then 'Asia/Nicosia'
            when 'America/Nuuk' then 'America/Godthab'
            when 'America/Punta_Arenas' then 'America/Santiago'
            else c.timezone
        end as contract_timezone, issued_at
    from invoice inv
    join contract c on c.id = inv.contract_id
    where to_char(inv.issued_at, 'YYYY-MM-DD') = to_char(date_trunc('month', now()), 'YYYY-MM-DD')
    and c.contract_type = 'eor'
    and inv.status in ('pending', 'preprocessing', 'processing', 'paid', 'open')
    and inv.type not in ('EOR_DEPOSIT', 'CREDIT_NOTE')
    and c.deleted_at is null
    and inv.deleted_at is null
    group by 1,2
    order by 1,2
)
select id, issued_at, (issued_at AT TIME ZONE contract_timezone) converted_issued_at
from input
where to_char((issued_at AT TIME ZONE contract_timezone), 'YYYY-MM-DD') = to_char(date_trunc('month', now())-interval '1 day', 'YYYY-MM-DD');


select to_char(date_trunc('month', now()+interval '1 month')-interval '1 day', 'YYYY-MM-DD'),
       to_char(date_trunc('month', now()+interval '1 month'), 'YYYY-MM-DD');

with inp as (
    select
       inv.id, case c.timezone
            when 'Europe/Saratov' then 'Etc/GMT-4'
            when 'Africa/Casablanca' then 'Etc/GMT-1'
            when 'Europe/Saratov' then 'Etc/GMT-4'
            when 'Asia/Atyrau' then 'Etc/GMT-5'
            when 'Asia/Qostanay' then 'Etc/GMT-6'
            when 'Asia/Yangon' then 'Asia/Rangoon'
            when 'Asia/Famagusta' then 'Asia/Nicosia'
            when 'America/Nuuk' then 'America/Godthab'
            when 'America/Punta_Arenas' then 'America/Santiago'
            else c.timezone
        end as contract_timezone, inv.issued_at
    from invoice inv
    join contract c on c.id = inv.contract_id
    where c.contract_type in ('eor')
)
select
       case
           when to_char((issued_at AT TIME ZONE contract_timezone), 'YYYY-MM-DD') = to_char(issued_at, 'YYYY-MM-DD') then 'The same day'
           when to_char((issued_at AT TIME ZONE contract_timezone), 'YYYY-MM-DD') < to_char(issued_at, 'YYYY-MM-DD') then 'Converted before issued'
           when to_char((issued_at AT TIME ZONE contract_timezone), 'YYYY-MM-DD') > to_char(issued_at, 'YYYY-MM-DD') then 'Converted after issued'
       end, count(1)
from inp
group by 1;


