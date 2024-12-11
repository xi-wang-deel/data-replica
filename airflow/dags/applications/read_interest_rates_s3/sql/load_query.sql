create or replace table {raw_db}.API.{table_name} -- noqa
    as
    select 
        t.$1 as date,
        t.$2 as currency,
        t.$3 as credit_base_rate,
        t.$4 as debit_base_rate,
        current_timestamp as updated_at
    from @s3_stage/interest_rates (file_format => 'csv_skip_header', pattern=>'.*[.]CSV') as t
    group by 1,2,3,4
