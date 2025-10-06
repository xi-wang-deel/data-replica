/****************************************************************
Check for new invoice statuses.
If there is a new value, please run this query manually.

insert into raw.public.data_integrity_value_check (
    table_name,
    column_name,
    value
)
select distinct
    'invoice',
    'status',
    i.status
from
    raw.deel_public.invoice i
    left join raw.public.data_integrity_value_check c
        on i.status = c.value
        and c.table_name = 'invoice'
        and c.column_name = 'status'
where 
    c.value is null
    and i.type is not null
****************************************************************/


select distinct
    i.status
from
    raw.deel_public.invoice i
    left join raw.public.data_integrity_value_check c
        on i.status = c.value
        and c.table_name = 'invoice'
        and c.column_name = 'status'
where 
    c.value is null
    and i.type is not null