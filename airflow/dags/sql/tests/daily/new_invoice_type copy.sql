/****************************************************************
Check for new invoice types.
If there is a new value, please run this query manually.

insert into raw.public.data_integrity_value_check (
    table_name,
    column_name,
    value
)
select distinct
    'invoice',
    'type',
    i.type
from
    raw.deel_public.invoice i
    left join raw.public.data_integrity_value_check c
        on i.type = c.value
        and c.table_name = 'invoice'
        and c.column_name = 'type'
where 
    c.value is null
    and i.type is not null
****************************************************************/


select distinct
    i.type
from
    raw.deel_public.invoice i
    left join raw.public.data_integrity_value_check c
        on i.type = c.value
        and c.table_name = 'invoice'
        and c.column_name = 'type'
where 
    c.value is null
    and i.type is not null