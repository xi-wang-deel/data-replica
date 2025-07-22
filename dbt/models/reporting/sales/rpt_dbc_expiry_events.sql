-- rpt_dbc_expiry_events
{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'dbc_expiries',
    unique_key = 'unique_key',
    tags = ['daily']
) }}

-- to account for timezone differences, we add a grace period of 12 hours after the expiry date (max timezone is UTC - 12 hours)
-- to allow for transactions processed after the expiry date
{% set pbc_transaction_grace_period_hours = 12 %}

{% set pbc_transaction_types = ('PREPAID_BILLING_FUNDING', 'PREPAID_BILLING_DEBIT', 'PREPAID_BILLING_REFUND_CREDIT',
        'PREPAID_BILLING_EXPIRED_CREDIT', 'PREPAID_BILLING_REFUND') %}

with all_expiry_events as (
    -- include all events
    select
        coalesce(y.organization_id, r.organization_id) as organization_id,
        r.unique_key is not null as has_no_contracts_remaining,
        case
            when has_no_contracts_remaining then 'no_contracts_remaining'
            else 'yearly'
        end as expiry_event_type,
        (coalesce(y.prepaid_credit_valid_to, r.prepaid_contract_valid_to) + interval '1 day')::date as dbc_expiry_date,

        -- no contracts remaining info
        r.unique_key as unique_key_no_contracts_remaining,

        -- yearly expiry info
        y.unique_key as unique_key_yearly,
        y.prepaid_credit_valid_to,
        y.paid_prepaid_credits_in_period,
        y.fee_consumption_to_date,
        y.consumption_threshold,
        y.consumption_delta,
        y.expired_paid_in_period,
        y.has_credit_rollover,
        y.credit_rollover_percent,
        y.max_credit_rollover_amount,
        y.elected_to_rollover,
        y.expired_elected_to_rollover,
        y.total_expiry as calculated_yearly_expiry
    from {{ ref('rpt_dbc_expiry_events_yearly') }} as y
        full outer join {{ ref('rpt_dbc_expiry_events_no_contracts_remaining') }} as r
            on
                y.organization_id = r.organization_id
                and y.prepaid_credit_valid_to = r.prepaid_contract_valid_to
),

pbc_balance_at_expiry_date as (
    select
        e.*,
        sum(t.amount) as pbc_balance_on_expiry_date,
        max(t.created_at) as pbc_balance_max_transaction_date
    from all_expiry_events as e
        left join {{ ref('stg_deel_public__fee_balance_transactions') }} as t
            on
                e.organization_id = t.organization_id
                and t.created_at < e.dbc_expiry_date + interval '{{ pbc_transaction_grace_period_hours }} hours'
                and t.canceled_at is null
                and t.type in {{ pbc_transaction_types }}
    group by all
),

final as (
    select
        -- expiry event info
        {{ dbt_utils.generate_surrogate_key(['organization_id', 'dbc_expiry_date']) }} as unique_key,
        organization_id,
        expiry_event_type,
        has_no_contracts_remaining,
        dbc_expiry_date,
        pbc_balance_on_expiry_date,
        pbc_balance_max_transaction_date,
        greatest(
            0,
            case
                when has_no_contracts_remaining = true then pbc_balance_on_expiry_date
                else least(calculated_yearly_expiry, pbc_balance_on_expiry_date) -- balance on expiry is lower if we already expired, or they paid their prepaid billing invoices AFTER the expiry date
            end
        ) as dbc_expiry_amount,

        -- no contracts remaining info
        unique_key_no_contracts_remaining,

        -- yearly expiry info
        unique_key_yearly,
        prepaid_credit_valid_to,
        paid_prepaid_credits_in_period,
        fee_consumption_to_date,
        consumption_threshold,
        consumption_delta,
        expired_paid_in_period,
        has_credit_rollover,
        credit_rollover_percent,
        max_credit_rollover_amount,
        elected_to_rollover,
        expired_elected_to_rollover,
        calculated_yearly_expiry
    from pbc_balance_at_expiry_date
)

select * from final
