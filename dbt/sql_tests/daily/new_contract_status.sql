/****************************************************************
Check for new contract types.
If there is a new value, please run this query manually.

insert into raw.public.data_integrity_value_check (
    table_name,
    column_name,
    value
)
select distinct
    'contract',
    'status',
    c.status
from
    raw.deel_public.contract c
    left join raw.public.data_integrity_value_check v
        on c.status = v.value
        and v.table_name = 'contract'
        and v.column_name = 'status'
where
    c.status is not null
    and v.value is null
****************************************************************/


select distinct
    c.status
from
    raw.deel_public.contract c
    left join raw.public.data_integrity_value_check v
        on c.status = v.value
        and v.table_name = 'contract'
        and v.column_name = 'status'
where
    c.status is not null
    and v.value is null