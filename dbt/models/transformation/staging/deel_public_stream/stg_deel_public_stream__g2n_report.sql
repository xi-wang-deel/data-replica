-- stg_deel_public_stream__g2n_report

{{
  config(
    materialized = 'view',
    schema = 'deel_public_stream',
    tags = ['ddd_source', 'estuary_staging']
  )
}}

with final as (
    select
        -- Primary Key
        id as g2n_report_id,

        -- IDs
        input_g2n_data_id,
        payroll_event_external_id,
        icp_country_id,
        pay_group_id,
        client_legal_entity_id,
        number_of_validations,
        updater_id,
        total_paid_through_deel,

        -- Strings
        net_salaries_payment_method,
        legal_entity_payer,
        pay_group_name,
        "_meta/op" as meta_op,
        net_salaries_payer,
        legal_entity_payment_method,

        -- Numerics
        total_cost,
        liabilities,
        payroll_event_external_version,
        gross_pay,
        number_of_errors,
        net_salaries,

        -- Booleans
        has_blocking_errors,

        -- Dates

        -- Timestamps

        -- Semi-structured data

        category_totals,

        -- Other
        deleted_at,
        work_cycle_end,
        updated_at,
        created_at,
        pay_date,
        flow_published_at,
        work_cycle_start

    from {{ source('deel_public_stream', 'g2n_report_live') }}
    where "_meta/op" != 'd'
)

select *
from final
