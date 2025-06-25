-- deel_dsp_timesheet_report.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'customer_analytics',
    tags = ['daily']
) }}

with dsp_report_base as (
    select *
    from {{ ref('amazon_dsp_report_base') }}
),

timesheets as (
    select *
    from {{ ref('stg_api__jiffy_timesheets_au_amazon') }}
),

final as (
    select
        drb.dsp_country,
        drb.company_name,
        drb.business_unit_code,
        drb.dsp_short_code,
        drb.delivery_station,
        drb.contract_id,
        drb.transporter_id,
        drb.legal_last_name,
        drb.legal_first_name,
        drb.job_title,
        ts.* exclude (contract_oid, unique_key, ingested_at)
    from dsp_report_base as drb
        left join timesheets as ts
            on drb.contract_id = ts.contract_oid
)

select *
from final