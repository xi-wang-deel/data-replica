-- int_captivateiq_quotas_current.sql

{{ config(
    materialized = 'table',
    schema = 'sales',
    tags = ['hourly']
) }}

with final as (
    select
        -- IDs
        captivateiq_assumptions_id,
        captivateiq_employee_id,
        object,
        payout_currency,
        employee_start_date,
        trim(split_part(split_part(captivate_iq_display_value, '(', 2), ')', 1)) as sf_user_id,
        quota_end_date,
        quota_updated_at,
        parsed_captivate_id_meta_data
    from {{ ref('stg_api__captivateiq_assumptions') }}
    qualify row_number() over (partition by captivateiq_employee_id, quota_end_date order by quota_updated_at desc) = 1 -- we want the latest row per employee if and quota end date
)

select * from final
