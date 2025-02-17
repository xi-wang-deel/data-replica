-- int_customer_success_order_forms.sql

{{
  config(
    materialized = 'table',
    schema = 'customer_success',
    tags = ['daily']
  )
}}

-- THIS MODEL SHOULD READ FROM THE OF SSOT ONCE AVAILABLE!

-- ALSO NEED TO HAVE SOME SORT OF UNIQUE IDENTIFIER FOR AN ORDER FORM!

-- Check the dates where each org had a valid order form in admin 
with prepaid_billing_order_forms as ( -- Get Prepaid Billing Order Forms range form Admin
    select distinct
        organization_id,
        'prepaid billing' as order_form_type,
        least_ignore_nulls(created_at::date, start_date) as start_date, -- Signature or OF Start, whichever comes first
        least_ignore_nulls(canceled_at::date, end_date) as end_date

    from
        {{ ref('stg_deel_public__prepaid_billing_client_contracts') }}
),

monthly_in_arrears_order_forms as ( -- Get Monthly-in-Arrears Order Forms rage from Salesforce (not available in admin)
    select distinct
        bo.organization_id,
        'monthly in arrears' as order_form_type,
        least_ignore_nulls(op.order_form_signed_date::date, op.quote_start_date) as start_date, -- Signature or OF Start, whichever comes first
        op.quote_end_date as end_date

    from
        {{ ref('int_salesforce_opportunities') }} as op
        left join {{ ref('base_organization') }} as bo
            on op.account_id = bo.account_id

    where
        lower(op.deal_type) = 'committed' -- Committed Opps = Order Forms
        and lower(op.deal_room_status) = 'won' -- Take only won OFs
        and lower(op.billing_term) = 'monthly in arrears' -- Filter for Monthly in Arrears, since Prepaid Billing is being handled in the CTE above
),

order_forms_union as (
    select * from prepaid_billing_order_forms

    union all

    select * from monthly_in_arrears_order_forms
),

final as (
    select
        -- IDs --
        {{ dbt_utils.generate_surrogate_key(['organization_id', 'order_form_type', 'start_date', 'end_date']) }}
            as unique_key,
        organization_id,

        -- Strings --
        order_form_type,

        -- Dates / Timestamps --
        start_date,
        end_date

    from
        order_forms_union
)

select *

from
    final
