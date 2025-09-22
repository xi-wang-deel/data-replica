-- stg_deel_eor_experience__incentive_plans.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_eor_experience',
    tags = ['hourly']
  )
}}


with final as (
    select
        -- IDs
        id as incentive_plan_id,
        eor_sow_id,
        deposit_invoice_id,
        jira_issue_id,
        rejected_by_user_id,
        agreement_template_instance_id,

        -- Strings
        title,
        incentive_plan_type,
        timeframe,
        status,
        conditions,
        deel_signature,
        employee_signature,
        rejection_reason,

        -- Numerics
        max_amount,
        deposit_amount,

        -- Booleans

        -- Dates
        effective_date::timestamp_tz as effective_date,

        -- Timestamps
        agreement_sent_at::timestamp_tz as agreement_sent_at,
        deel_signed_at::timestamp_tz as deel_signed_at,
        employee_signed_at::timestamp_tz as employee_signed_at,
        rejected_at::timestamp_tz as rejected_at,
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,

        -- Semi-structured data
        parse_json(sales_quota_details) as sales_quota_details

    from
        {{ source('deel_eor_experience_stream', 'incentive_plans') }}
    where "_meta/op" != 'd'

)

select *
from final
