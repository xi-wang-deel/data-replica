-- rpt_account_attribution_daily

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'commissions',
    tags = ["salesforce"]
) }}

with
dim_organization as (select * from {{ ref('dim_organization') }}),

dim_date as (select * from {{ ref('dim_date') }}),

int_salesforce_accounts_daily as (select * from {{ ref('int_salesforce_accounts_daily') }}),

salesforce_accounts as (select * from {{ ref('salesforce_accounts') }}),

fact_invoices as (select * from {{ ref('fact_invoices') }}),

historical_assignment as (
    select
        do.organization_id,
        do.account_id,
        coalesce(do.account_name, do.name) as company_name,
        dd.date,
        coalesce(
            sad.account_owner_id,
            sa.account_owner_id_current,
            lag(sad.account_owner_id, -1) ignore nulls over (partition by do.organization_id order by dd.date),
            sa0.account_owner_id_current
        ) as account_owner_id,
        case
            when sad.account_owner_id is not null then 'Account History'
            when sa.account_owner_id_current is not null then 'Current Date'
            when
                lag(sad.account_owner_id, -1) ignore nulls over (partition by do.organization_id order by dd.date) is not null
                then 'First Attribution'
            else 'Fallback Current'
        end as attribution_rule,
        case
            when sad.ae_territory_designation is not null then sad.ae_territory_designation
            when sa.ae_territory_designation is not null then sa.ae_territory_designation
            when dd.date >= '2024-07-01' and sa0.ae_territory_designation is not null then sa0.ae_territory_designation -- needed as the field was implemented mid month and needed for all of July
            when
                dd.date >= '2024-07-01'
                then lag(sad.ae_territory_designation, -1) ignore nulls over (partition by do.organization_id order by dd.date)
        end as ae_territory_designation
    from dim_organization as do
        left join dim_date as dd
            on
                dd.date >= do.created_date::date
                and dd.date <= current_date
        left join int_salesforce_accounts_daily as sad
            on
                do.organization_id = sad.organization_id
                and dd.date = sad.partition_date
        left join salesforce_accounts as sa
            on
                do.account_id = sa.account_id
                and dd.date = current_date
        left join salesforce_accounts as sa0
            on do.organization_id = sa0.organization_id
),

org_payments as (
    select
        organization_id,
        date_trunc('month', paid_at::date) as paid_month,
        min(paid_at) as first_payment_or_deposit,
        max(paid_at) as last_payment_or_deposit
    from fact_invoices
    where
        type in (
            'BENEFITS_ADMIN_FEE',
            'DEEL_PERCENTAGE_FEE',
            'ENTITY_SETUP_SERVICE',
            'EOR_DEPOSIT',
            'EOR_FIRST_PAYMENT',
            'EOR_MANAGEMENT_FEE',
            'GLOBAL_PAYROLL_FEES',
            'LEGAL_CONSULTING',
            'LEGAL_EQUITY',
            'MISSING_SAAS_FEE',
            'MOBILITY_OFFCYCLE',
            'OFFICE_SOLUTION_SERVICE',
            'PAYMENT',
            'PEO',
            'SHIELD_DEPOSIT',
            'SHIELD_PERCENTAGE_MANAGEMENT_FEE',
            'SHIELD_STANDALONE_MANAGEMENT_FEE',
            'US_PAYROLL',
            'US_PAYROLL_FEE'
        )
        and paid_at is not null
        and status not in ('failed', 'refunded')
        and is_parent_invoice = false
    group by 1, 2
),

org_payment_window as (
    select
        organization_id,
        paid_month,
        first_payment_or_deposit,
        datediff(
            'day',
            lag(last_payment_or_deposit) over (partition by organization_id order by paid_month),
            first_payment_or_deposit
        ) as days_since_last_payment_or_deposit
    from org_payments
    qualify
        days_since_last_payment_or_deposit >= 180
        or days_since_last_payment_or_deposit is null
),

crediting_buckets as (
    select
        organization_id,
        first_payment_or_deposit::date as bucket_start,
        coalesce(
            dateadd('day', -1, lag(first_payment_or_deposit::date) over (partition by organization_id order by paid_month desc)),
            current_date
        ) as bucket_end,
        row_number() over (partition by organization_id order by bucket_start) as window_number
    from org_payment_window
),

final as (
    select
        ha.*,
        cb0.bucket_start as first_crediting_window_start_date,
        coalesce(cb1.bucket_start, cb0.bucket_start) as restarted_crediting_window_start_date
    from historical_assignment as ha
        left join crediting_buckets as cb1
            on
                ha.organization_id = cb1.organization_id
                and ha.date >= cb1.bucket_start
                and ha.date <= cb1.bucket_end
        left join crediting_buckets as cb0
            on
                ha.organization_id = cb0.organization_id
                and cb0.window_number = 1
)

select * from final
