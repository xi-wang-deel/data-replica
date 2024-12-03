select count(*) = 0 as is_valid
from {raw_db}.API.{table_name} -- noqa
where 
    not regexp_like(date, '^[0-9]{{2}}-[A-Z]{{3}}-[0-9]{{2}}')
    or not regexp_like(currency, '^[A-Z]{{3}}')
    or try_to_double(credit_base_rate) IS NULL
    or try_to_double(debit_base_rate) IS NULL
