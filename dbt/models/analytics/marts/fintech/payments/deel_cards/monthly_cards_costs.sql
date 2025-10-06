-- monthly_card_costs.sql

{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "deel_cards",
    tags = ["hourly"]
) }}

select
    -- Dates
    date_trunc('month', paid_at) as month,

    -- IDs
    contractor_profile_id as contractor_id,
    {{ dbt_utils.generate_surrogate_key(['month', 'contractor_id']) }} as primary_key,

    -- Strings

    -- Numerics
    sum(amount_usd) as amount_usd

    -- Booleans

    -- Timestamps

    -- Semi-structured data

from
    {{ ref('int_child_invoices') }}
where
    team_id = 34784
    and is_paid = true
    and contract_id > 0
    and is_parent_invoice = false
group by 1, 2
