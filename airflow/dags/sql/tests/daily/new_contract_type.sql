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
    'type',
    c.contract_type
from
    raw.deel_public.contract c
    left join raw.public.data_integrity_value_check v
        on c.contract_type = v.value
        and v.table_name = 'contract'
        and v.column_name = 'type'
where
    c.contract_type is not null
    and v.value is null
****************************************************************/


select distinct
    c.contract_type
from
    raw.deel_public.contract c
    left join raw.public.data_integrity_value_check v
        on c.contract_type = v.value
        and v.table_name = 'contract'
        and v.column_name = 'type'
where
    c.contract_type is not null
    and v.value is null