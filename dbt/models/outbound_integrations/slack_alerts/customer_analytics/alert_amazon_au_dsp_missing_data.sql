-- alert_amazon_au_dsp_missing_data.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'slack_alerts',
    tags = ['slack_alerts']
) }}

with final as (
    select
        company_name,
        contract_id,
        business_unit_code,
        dsp_short_code,
        delivery_station,
        transporter_id,
        concat('https://app.deel.com/people/', deel_people_id) as deel_app_link
    from {{ ref('amazon_dsp_report_base') }}
    where
        dsp_country = 'australia'
        and (
            business_unit_code is null
            or dsp_short_code is null
            or delivery_station is null
            or transporter_id is null
        )
)

select *
from final
