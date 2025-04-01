-- rpt_fintech_revenue_monthly_org_contract

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'finance',
    tags = ['hourly']
) }}

with base_parent_invoices as (-- All unique parent invoices revenue
    select
        'payin' as type,
        invoice_id,
        organization_id,
        paid_at,
        payment_amount_usd,
        fx_payin_spread_usd,
        coalesce(fintech_fx_shield_revenue_usd, 0) as fintech_fx_shield_revenue_usd,
        fintech_revenue_usd,
        (coalesce(fx_payin_spread_usd, 0) + coalesce(fintech_fx_shield_revenue_usd, 0)) > 0 as has_fx

    from {{ ref('fintech__margin_payin') }}
    where
        unique_invoice_filter = true
        and payin_id != '8b76899e1b1d7f8ac106120281f419a2' --hotfix for dag error, slack link: https://letsdeel.slack.com/archives/C06BXR86VJ7/p1743540550171349
),

child_and_credit_notes_invoices as (
    {{ dbt_utils.union_relations([
        ref('int_child_invoices'),
        ref('int_credit_notes')
    ]) }}
),

base_child_invoices as (-- all child invoices with contract aggregation
    select
        ci.invoice_id,
        ci.parent_invoice_id,
        ci.currency,
        ci.payment_currency,
        round(ci.amount_usd, 2) as amount_usd,
        round(ci.payment_amount_usd, 2) as payment_amount_usd,
        ci.status,
        ci.currency != ci.payment_currency as is_fx_invoices,
        case
            when dc.contract_type in ('eor', 'eor_management_fee', 'eor_one_off_management_fee') then 'eor'
            when dc.contract_type in ('ongoing_time_based', 'pay_as_you_go_time_based', 'payg_milestones', 'payg_tasks') then 'ic'
            when dc.contract_type in ('gp_client_agreement', 'global_payroll') then 'gp'
            else 'others'
        end as contract_aggregation, --definition from revenue dashboard

        -- calculate the fx % per product
        round(
            sum(round(ci.payment_amount_usd, 2)) over (partition by ci.parent_invoice_id, contract_aggregation),
            2
        )
            as total_product_payment_amount_usd,
        round(div0(round(ci.payment_amount_usd, 2), total_product_payment_amount_usd), 2) as p_product_child_amount,

        -- calculate the product aggregation percentage inside the invoice
        round(sum(round(ci.payment_amount_usd, 2)) over (partition by ci.parent_invoice_id), 2) as total_payment_amount_usd,
        round(div0(round(ci.payment_amount_usd, 2), total_payment_amount_usd), 2) as p_child_amount
    from child_and_credit_notes_invoices as ci
        left join {{ ref('dim_contracts') }} as dc
            on ci.contract_id = dc.contract_id
    where
        ci.is_parent_invoice = false
        and ci.payment_amount != 0
),

base_child_invoices_fx_perc as (-- calculate for each parent invoice how much of the invoice amount is FX, by looking at the child invoices
    select
        parent_invoice_id,
        contract_aggregation,
        sum(iff(is_fx_invoices, p_product_child_amount, 0)) as p_fx_invoices,
        sum(p_child_amount) as p_product_aggregation_invoice,
        -- support
        count(distinct contract_aggregation) as count_contract_aggregation,
        sum(p_product_child_amount) / count_contract_aggregation as check_p,
        count(*) as count_invoices
    from base_child_invoices
    group by all
),

base_fx_invoices as (-- join parent invoices and the child invoice FX %
    select
        bp.type,
        bp.invoice_id,
        bp.organization_id,
        bp.paid_at,
        bc.contract_aggregation,
        bp.payment_amount_usd,
        bc.p_product_aggregation_invoice,
        bp.payment_amount_usd * bc.p_product_aggregation_invoice as product_payment_amount,
        bc.p_fx_invoices,
        product_payment_amount * bc.p_fx_invoices as fx_payment_amount_usd,

        sum(fx_payment_amount_usd) over (partition by bc.parent_invoice_id) as total_fx_payment_amount_usd,
        div0(fx_payment_amount_usd, total_fx_payment_amount_usd) as p_fx_amount,
        bp.fx_payin_spread_usd as total_fx_payin_spread_usd,
        bp.fx_payin_spread_usd * p_fx_amount as fx_payin_spread_usd,
        bc.count_contract_aggregation

    from base_parent_invoices as bp
        left join base_child_invoices_fx_perc as bc
            on bp.invoice_id = bc.parent_invoice_id
),

base_fx_invoices_agg as (-- calculate the ratios of FX GMV / GMV and FX spread revenue / FX GMV
    select
        date_trunc(month, paid_at) as month,
        organization_id,
        contract_aggregation,
        round(sum(product_payment_amount), 0) as ref_payment_amount_usd,
        round(sum(fx_payment_amount_usd), 0) as ref_fx_payment_amount_usd,
        round(sum(fx_payin_spread_usd), 0) as ref_fx_payin_spread_usd,
        div0(ref_fx_payment_amount_usd, ref_payment_amount_usd) as ref_ratio_fx_payment_payment,
        div0(ref_fx_payin_spread_usd, ref_fx_payment_amount_usd) as ref_ratio_fx_revenue_fx_payment
    from base_fx_invoices
    group by all
),

base_fx_invoices_agg_reference_and_previous_month as (-- join month and previous month
    select
        case
            when previous.month is not null and ref_month.month is not null then 'ref + revious'
            when previous.month is not null and ref_month.month is null then 'only previous month'
            when previous.month is null and ref_month.month is not null then 'only ref month'
        end as join_type,
        coalesce(previous.organization_id, ref_month.organization_id) as organization_id,
        to_date(coalesce(ref_month.month, dateadd(month, 1, previous.month))) as month,
        to_date(coalesce(previous.month, dateadd(month, -1, ref_month.month))) as previous_month,
        coalesce(coalesce(previous.contract_aggregation, ref_month.contract_aggregation), '') as contract_aggregation,

        coalesce(previous.ref_payment_amount_usd, 0) as previous_payment_amount_usd,
        coalesce(previous.ref_fx_payin_spread_usd, 0) as previous_fx_payin_spread_usd,
        coalesce(previous.ref_fx_payment_amount_usd, 0) as previous_fx_payment_amount_usd,
        previous.ref_ratio_fx_payment_payment as previous_ratio_fx_payment_payment,
        previous.ref_ratio_fx_revenue_fx_payment as previous_ratio_fx_revenue_fx_payment,

        coalesce(ref_month.ref_payment_amount_usd, 0) as ref_payment_amount_usd,
        coalesce(ref_month.ref_fx_payin_spread_usd, 0) as ref_fx_payin_spread_usd,
        coalesce(ref_month.ref_fx_payment_amount_usd, 0) as ref_fx_payment_amount_usd,
        ref_month.ref_ratio_fx_payment_payment as ref_ratio_fx_payment_payment,
        ref_month.ref_ratio_fx_revenue_fx_payment as ref_ratio_fx_revenue_fx_payment,
        dim_organization.max_churn_month,
        dim_organization.first_due_date,
        dim_organization.first_payment_date,
        dim_organization.account_type,
        dim_organization.is_churn,
        dim_organization.last_saas_revenue_date

    from base_fx_invoices_agg as ref_month
        full outer join base_fx_invoices_agg as previous
            on
                ref_month.month = dateadd(month, +1, previous.month)
                and coalesce(previous.organization_id, 0) = coalesce(ref_month.organization_id, 0)
                and coalesce(previous.contract_aggregation, '') = coalesce(ref_month.contract_aggregation, '')
        left join {{ ref('dim_organization') }} as dim_organization
            on coalesce(previous.organization_id, ref_month.organization_id) = dim_organization.organization_id
),

final as (-- calculate the revenue impact for each month and parameter
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['month', 'organization_id', 'contract_aggregation']) }} as unique_key,
        organization_id,
        -- Strings
        join_type,
        contract_aggregation,
        account_type,
        case
            when month = date_trunc(month, first_payment_date) then 'new company'
            when month = dateadd(month, 1, date_trunc(month, last_saas_revenue_date)) and is_churn = true then 'churn' -- we can analyse this only after 2 months
            else 'normal'
        end as revenue_type,
        -- Numerics
        coalesce(round(ref_payment_amount_usd, 2), 0) as gmv_usd,
        coalesce(round(ref_fx_payin_spread_usd, 2), 0) as fx_payin_spread_usd,
        coalesce(round(ref_fx_payment_amount_usd, 2), 0) as fx_gmv_usd,
        coalesce(round(ref_ratio_fx_payment_payment, 4), 0) as ratio_fx_gmv_usd,
        coalesce(round(ref_ratio_fx_revenue_fx_payment, 4), 0) as ratio_fx_revenue_fx_gmv_usd,
        previous_payment_amount_usd,
        coalesce(round(previous_payment_amount_usd, 2), 0) as previous_gmv_usd,
        coalesce(round(previous_fx_payin_spread_usd, 2), 0) as previous_fx_payin_spread_usd,
        coalesce(round(previous_fx_payment_amount_usd, 2), 0) as previous_fx_gmv_usd,
        coalesce(round(previous_ratio_fx_payment_payment, 4), 0) as previous_ratio_fx_gmv_usd,
        coalesce(round(previous_ratio_fx_revenue_fx_payment, 4), 0) as previous_ratio_fx_revenue_fx_gmv_usd,
        fx_payin_spread_usd - previous_fx_payin_spread_usd as fx_revenue_diff_usd,
        round(
            coalesce(gmv_usd, 0) * coalesce(previous_ratio_fx_gmv_usd, 0) * coalesce(previous_ratio_fx_revenue_fx_gmv_usd, 0),
            2
        ) as hypothetical_gmv_usd,
        case
            when previous_gmv_usd = 0 then fx_payin_spread_usd
            when gmv_usd = 0 then previous_fx_payin_spread_usd * -1
            else
                round(
                    (coalesce(gmv_usd, 0) - coalesce(previous_gmv_usd, 0))
                    * coalesce(previous_ratio_fx_gmv_usd, 0)
                    * coalesce(previous_ratio_fx_revenue_fx_gmv_usd, 0),
                    2
                )
        end as fx_impact_gmv_usd,
        case
            when abs(fx_impact_gmv_usd) = fx_payin_spread_usd + previous_fx_payin_spread_usd then 0
            when previous_fx_gmv_usd = 0 then fx_payin_spread_usd
            when fx_gmv_usd = 0 then previous_fx_payin_spread_usd * -1
            else
                round(
                    gmv_usd
                    * ratio_fx_revenue_fx_gmv_usd
                    * (ratio_fx_gmv_usd - previous_ratio_fx_gmv_usd),
                    2
                )
        end as fx_impact_fx_gmv_ratio_usd,
        case
            when previous_gmv_usd * previous_fx_gmv_usd * gmv_usd * fx_gmv_usd = 0
                then 0
            else
                round(
                    (ratio_fx_revenue_fx_gmv_usd - previous_ratio_fx_revenue_fx_gmv_usd)
                    * ratio_fx_gmv_usd
                    * gmv_usd,
                    2
                )
        end as fx_impact_revenue_fx_ratio_usd,
        round(
            fx_revenue_diff_usd
            - fx_impact_gmv_usd
            - fx_impact_fx_gmv_ratio_usd
            - fx_impact_revenue_fx_ratio_usd, 2)
            as fx_residual_usd,
        -- Booleans
        is_churn,
        -- Dates
        month,
        previous_month,
        -- Timestamps
        max_churn_month,
        first_due_date,
        first_payment_date,
        last_saas_revenue_date
        -- Semi-structured data
    from base_fx_invoices_agg_reference_and_previous_month
)

select *
from final
