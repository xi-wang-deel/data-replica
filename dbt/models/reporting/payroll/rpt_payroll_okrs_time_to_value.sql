-- rpt_payroll_okrs_time_to_value.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payroll',
    unique_key = 'payroll_legal_entity_id',
    tags = ['daily']
) }}

with gainsight_start_date as (
    select
        gpe.payroll_legal_entity_id,
        gpe.legal_entity_name,
        sp.actual_start_date as onboarding_start_date
    from {{ ref('int_gainsight_success_plan') }} as sp
        inner join {{ ref('dim_gp_entities') }} as gpe
            on sp.entity_id = gpe.payroll_legal_entity_id
    where
        sp.success_plan_status = 'Complete'
        and gpe.is_payroll_entity_setting_active = true
    qualify row_number() over (partition by sp.entity_id order by sp.actual_start_date) = 1
),

invoices as (
    select
        invoice_id,
        contract_id,
        due_date,
        type,
        admin_dash_link,
        created_at
    from {{ ref('int_child_invoices') }}
    union all
    select
        invoice_id,
        contract_id,
        due_date,
        type,
        admin_dash_link,
        created_at
    from {{ ref('int_payment_statements') }}
    union all
    select
        invoice_id,
        contract_id,
        due_date,
        type,
        admin_dash_link,
        created_at
    from {{ ref('int_refund_statements') }}
),

invoice_contract as (
    select
        c.client_legal_entity_id,
        i.invoice_id,
        i.created_at as invoice_created_at,
        i.due_date as invoice_due_date,
        i.admin_dash_link as invoice_admin_dash_link
    from invoices as i
        inner join {{ ref('int_contracts') }} as c
            on i.contract_id = c.contract_id
    where
        c.contract_type = 'gp_client_agreement'
    qualify row_number() over (partition by c.client_legal_entity_id order by i.due_date) = 1
),

final as (
    select
        -- IDs
        gsd.payroll_legal_entity_id,
        ic.invoice_id,

        -- Strings
        gsd.legal_entity_name,
        ic.invoice_admin_dash_link,

        -- Numerics
        datediff('days', gsd.onboarding_start_date, ic.invoice_due_date) as entity_time_to_value,

        -- Booleans

        -- Dates
        gsd.onboarding_start_date,

        -- Timestamps
        ic.invoice_created_at,
        ic.invoice_due_date

    from gainsight_start_date as gsd
        left join invoice_contract as ic
            on gsd.payroll_legal_entity_id = ic.client_legal_entity_id
    where
        entity_time_to_value > 0
)

select * from final
