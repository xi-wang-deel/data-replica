{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "eor",
    tags = ["hourly", "eor"]
) }}

select
    payslip_id,
    eor_contract_id,
    employee_profile_id,
    from_date as cycle_start,
    to_date as cycle_end,
    filename,
    status,
    rejected_by_user_id,
    rejected_at,
    rejected_reason,
    uploader_user_id,
    uploaded_at,
    created_at,
    updated_at,
    deleted_at,
    iff(row_number() over (partition by eor_contract_id order by created_at desc) = 1, true, false) as is_most_recent,
    case
        when datediff('day',created_at,current_date()) > 30 then ' 30 days +'
        else to_char(created_at,'yyyy-mm-dd')
    end as created_date_category
from
    {{ active_snapshot('eor_payslips_snapshot') }}
where eor_contract_id is not null
