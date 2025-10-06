-- stg_api__jiffy_timesheets_au_amazon.sql

{{
  config(
    materialized = 'view',
    schema = 'api',
    tags = ['hourly']
  )
}}

with final as (
    select
        "ASSOCIATE ID"::text as contract_oid,
        TRY_TO_DATE("TIMECARD DATE", 'DD/MM/YYYY')::date as timecard_date,
        "PAY PERIOD START DATE"::date as pay_period_start_date,
        "PAY PERIOD END DATE"::date as pay_period_end_date,
        "REGULAR HOURS"::float as regular_hours,
        "OVERTIME HOURS"::float as overtime_hours,
        "TOTAL TIMECARD HOURS"::float as total_timecard_hours,
        "MEALBREAK IFA" as mealbreak_ifa,
        type,
        CASE
            WHEN "PUNCH IN (ORIGINAL)" IS NULL OR TRIM("PUNCH IN (ORIGINAL)") = ''
            THEN NULL
            ELSE TO_TIMESTAMP("PUNCH IN (ORIGINAL)", 'DD/MM/YYYY HH12:MI:SS AM')::timestamp_ntz
        END as punch_in_original,
        CASE
            WHEN "PUNCH OUT (ORIGINAL)" IS NULL OR TRIM("PUNCH OUT (ORIGINAL)") = ''
            THEN NULL
            ELSE TO_TIMESTAMP("PUNCH OUT (ORIGINAL)", 'DD/MM/YYYY HH12:MI:SS AM')::timestamp_ntz
        END as punch_out_original,
        CASE
            WHEN "PUNCH IN (FINAL)" IS NULL OR TRIM("PUNCH IN (FINAL)") = ''
            THEN NULL
            ELSE TO_TIMESTAMP("PUNCH IN (FINAL)", 'DD/MM/YYYY HH12:MI:SS AM')::timestamp_ntz
        END as punch_in_final,
        CASE
            WHEN "PUNCH OUT (FINAL)" IS NULL OR TRIM("PUNCH OUT (FINAL)") = ''
            THEN NULL
            ELSE TO_TIMESTAMP("PUNCH OUT (FINAL)", 'DD/MM/YYYY HH12:MI:SS AM')::timestamp_ntz
        END as punch_out_final,
        "MANUALLY MODIFIED" as manually_modified,
        "MODIFIED BY (ID)" as modified_by_id,
        "MODIFIED BY (NAME)" as modified_by_name,
        "FINAL RECORD APPROVED BY EMPLOYEE" as final_record_approved_by_employee,
        "FINAL RECORD APPROVED BY EMPLOYEE ON" as final_record_approved_by_employee_on,
        hour,
        _audit_created_date as ingested_at

    from {{ source('api', 'jiffy_trc') }}
)

select
    {{ dbt_utils.generate_surrogate_key(['ingested_at', 'contract_oid', 'timecard_date']) }} as unique_key,
    *
from final
