-- rpt_fintech_revenue_monthly_rev_stream_diff.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'finance',
    tags = ['hourly']
) }}

with child_and_credit_notes_invoices as (
    {{ dbt_utils.union_relations([
        ref('int_child_invoices'),
        ref('int_credit_notes')
    ]) }}
),

base_parent_invoices as ( -- parent invoices paid pay-in
    select
        'payin' as type,
        invoice_id,
        organization_id,
        paid_at,
        provider,
        payment_amount_usd,
        fintech_revenue_usd,
        fx_payin_spread_usd,
        provider_variable_revenue_usd,
        payin_provider_fixed_revenue_usd,
        payment_fees_revenue_usd,
        service_fees_revenue_usd,
        shield_revenue_usd

    from {{ ref('fintech__margin_payin') }}
    where
        unique_invoice_filter = true
        and payin_id != '8b76899e1b1d7f8ac106120281f419a2' -- hotfix to unblock dag: https://letsdeel.slack.com/archives/C06BXR86VJ7/p1743540550171349
),

---- Revenue Stream Diff ----
base_payin as ( -- aggregate parent invoices paid payin revenue per month
    select
        to_date(date_trunc(month, paid_at)) as paid_month,
        round(sum(provider_variable_revenue_usd), 0) as provider_variable_usd,
        round(sum(fx_payin_spread_usd), 0) as fx_pread_usd,
        round(sum(payin_provider_fixed_revenue_usd), 0) as provider_fixed_usd,
        round(sum(payment_fees_revenue_usd), 0) as payment_fees_usd,
        round(sum(service_fees_revenue_usd), 0) as service_fees_usd,
        round(sum(shield_revenue_usd), 0) as shield_revenue_usd

    from base_parent_invoices
    group by all
),

base_monthly as ( --get other pay-in revenue.
    select
        month as paid_month,
        round(sum(iff(sub_type = 'not_paid_invoices', revenue_usd, 0)), 0) as not_paid_invoices_usd,
        round(sum(iff(sub_type = 'late_payment_fee', revenue_usd, 0)), 0) as late_payment_fee_usd,
        round(sum(iff(sub_type = 'refund', revenue_usd, 0)), 0) as refund_usd,
        round(sum(revenue_usd), 0) as fintech_revenue_usd
    from {{ ref('monthly_fintech_margin') }}
    where
        type = 'payin_margin'
    group by all
),

base_all_revenue as ( --join all payin revenue
    select
        bp.paid_month,
        bp.provider_variable_usd,
        bp.fx_pread_usd,
        bp.provider_fixed_usd,
        bm.refund_usd,
        bm.not_paid_invoices_usd,
        bm.late_payment_fee_usd,
        bm.fintech_revenue_usd
    from base_payin as bp
        left join base_monthly as bm
            on bp.paid_month = bm.paid_month
),

rev_stream_diff as ( -- calculate the MoM diff for all relevant pay-in revenue streams
    select
        ref_month.paid_month as ref_month,
        previous_month.paid_month as previous_month,
        ref_month.provider_variable_usd as ref_provider_variable_usd,
        ref_month.fx_pread_usd as ref_fx_spread_usd,
        ref_month.provider_fixed_usd as ref_provider_fixed_usd,
        ref_month.not_paid_invoices_usd as ref_not_paid_invoices_usd,
        ref_month.late_payment_fee_usd as ref_late_payment_fee_usd,
        ref_month.refund_usd as ref_refund_usd,
        ref_month.fintech_revenue_usd as ref_fintech_revenue_usd,

        previous_month.provider_variable_usd as previous_provider_variable_usd,
        previous_month.fx_pread_usd as previous_fx_spread_usd,
        previous_month.provider_fixed_usd as previous_provider_fixed_usd,
        previous_month.not_paid_invoices_usd as previous_not_paid_invoices_usd,
        previous_month.late_payment_fee_usd as previous_late_payment_fee_usd,
        previous_month.refund_usd as previous_refund_usd,
        previous_month.fintech_revenue_usd as previous_fintech_revenue_usd,

        coalesce(ref_provider_variable_usd, 0) - coalesce(previous_provider_variable_usd, 0) as impact_provider_variable_usd,
        coalesce(ref_fx_spread_usd, 0) - coalesce(previous_fx_spread_usd, 0) as impact_fx_spread_usd,
        coalesce(ref_provider_fixed_usd, 0) - coalesce(previous_provider_fixed_usd, 0) as impact_provider_fixed_usd,
        coalesce(ref_not_paid_invoices_usd, 0) - coalesce(previous_not_paid_invoices_usd, 0) as impact_not_paid_invoices_usd,
        coalesce(ref_refund_usd, 0) - coalesce(previous_refund_usd, 0) as impact_refund_usd,
        coalesce(ref_late_payment_fee_usd, 0) - coalesce(previous_late_payment_fee_usd, 0) as impact_late_payment_fee_usd,
        (ref_fintech_revenue_usd - previous_fintech_revenue_usd)
        - (
            impact_provider_variable_usd
            + impact_fx_spread_usd
            + impact_provider_fixed_usd
            + impact_not_paid_invoices_usd
            + impact_refund_usd
            + impact_late_payment_fee_usd
        ) as rev_stream_residual_usd

    from base_all_revenue as ref_month
        left join base_all_revenue as previous_month
            on ref_month.paid_month = dateadd(month, +1, previous_month.paid_month)
),

---- FX GMV bridge Diff ----
/*
    Explain the FX spread revenue in 3 parameters: GMV Impact, FX GMV impact and FX spread (%)
 */

base_child_invoices as ( -- child invoices. Calculate what each child represents in the parent invoice amount
    select
        invoice_id,
        parent_invoice_id,
        currency,
        payment_currency,
        amount_usd,
        payment_amount_usd,
        status,
        sum(payment_amount_usd) over (partition by parent_invoice_id) as total_payment_amount_usd,
        div0(payment_amount_usd, total_payment_amount_usd) as p_child_amount,
        currency != payment_currency as is_fx_invoices
    from child_and_credit_notes_invoices
),

base_child_invoices_fx_perc as ( -- calculate for all parent invoices what is the % (in USD) of child invoices with FX
    select
        parent_invoice_id,
        sum(iff(is_fx_invoices, p_child_amount, 0)) as p_fx_invoices
    from base_child_invoices
    group by all
),

base_fx_invoices as ( -- For paid parent invoices, get the pay-in payment amount, invoice_fx_payment_amount_usd, fx spread revenue, total fintech revenue
    select
        bp.type,
        bp.invoice_id,
        bp.organization_id,
        bp.paid_at,
        bp.provider,
        bp.payment_amount_usd as invoice_payment_amount_usd,
        bp.fx_payin_spread_usd as invoice_fx_payin_spread_usd,
        bp.fintech_revenue_usd as invoice_fintech_revenue_usd,
        bc.p_fx_invoices,

        bp.payment_amount_usd * bc.p_fx_invoices as invoice_fx_payment_amount_usd

    from base_parent_invoices as bp
        left join base_child_invoices_fx_perc as bc
            on bp.invoice_id = bc.parent_invoice_id
),

base_fx_invoices_agg as (-- aggregate per month the GMV, FX GMV, FX spread and the ratio.
    select
        to_date(date_trunc(month, bf.paid_at)) as paid_month,
        sum(bf.invoice_payment_amount_usd) as payment_amount_usd,
        sum(bf.invoice_fx_payment_amount_usd) as fx_payment_amount_usd,
        sum(bf.invoice_fx_payin_spread_usd) as fx_payin_spread_usd,
        div0(fx_payment_amount_usd, payment_amount_usd) as ratio_fx_gmv_usd,
        div0(fx_payin_spread_usd, fx_payment_amount_usd) as ratio_fx_revenue_fx_gmv_usd
    from base_fx_invoices as bf
    group by all
),

gmv_bridge_diff as (
    /*
    Calculating the bridge (diff) of the FX spread revenue.
    The goal is to explain the MoM change in revenue analysing the impact of 3 variables: GMV, FX GMV and FX spread.
    This section will calculate the % impact of each parameter in the revenue change
     */
    select
        ref.paid_month as ref_month,
        previous.paid_month as previous_month,

        ref.payment_amount_usd as ref_gmv_usd,
        ref.fx_payin_spread_usd as ref_fx_payin_spread_usd,
        ref.fx_payment_amount_usd as ref_fx_gmv_usd,
        ref.ratio_fx_gmv_usd as ref_ratio_fx_gmv_usd,
        ref.ratio_fx_revenue_fx_gmv_usd as ref_ratio_fx_revenue_fx_gmv_usd,
        previous.payment_amount_usd as previous_gmv_usd,
        previous.fx_payin_spread_usd as previous_fx_payin_spread_usd,
        previous.fx_payment_amount_usd as previous_fx_gmv_usd,
        previous.ratio_fx_gmv_usd as previous_ratio_fx_gmv_usd,
        previous.ratio_fx_revenue_fx_gmv_usd as previous_ratio_fx_revenue_fx_gmv_usd,
        ref.fx_payin_spread_usd - previous.fx_payin_spread_usd as revenue_diff_usd,
        round(
            ref_gmv_usd * previous_ratio_fx_gmv_usd * previous_ratio_fx_revenue_fx_gmv_usd,
            2
        ) as hypothetical_ref_gmv_usd, --
        case
            when previous_gmv_usd = 0 then ref_fx_payin_spread_usd
            when ref_gmv_usd = 0 then previous_fx_payin_spread_usd * -1
            else
                round(
                    (ref_gmv_usd - previous_gmv_usd)
                    * previous_ratio_fx_gmv_usd
                    * previous_ratio_fx_revenue_fx_gmv_usd,
                    2
                )
        end as fx_impact_gmv_usd,
        case
            when abs(fx_impact_gmv_usd) = ref_fx_payin_spread_usd + previous_fx_payin_spread_usd then 0
            when previous_fx_gmv_usd = 0 then ref_fx_payin_spread_usd
            when ref_fx_gmv_usd = 0 then previous_fx_payin_spread_usd * -1
            else
                round(
                    ref_gmv_usd
                    * ref_ratio_fx_revenue_fx_gmv_usd
                    * (ref_ratio_fx_gmv_usd - previous_ratio_fx_gmv_usd),
                    2
                )
        end as fx_impact_fx_gmv_ratio_usd,
        case
            when previous_gmv_usd * previous_fx_gmv_usd * ref_gmv_usd * ref_fx_gmv_usd = 0
                then 0
            else
                round(
                    (ref_ratio_fx_revenue_fx_gmv_usd - previous_ratio_fx_revenue_fx_gmv_usd)
                    * ref_ratio_fx_gmv_usd
                    * ref_gmv_usd,
                    2
                )
        end as fx_impact_revenue_fx_ratio_usd,
        round(
            revenue_diff_usd
            - fx_impact_gmv_usd
            - fx_impact_fx_gmv_ratio_usd
            - fx_impact_revenue_fx_ratio_usd, 2)
            as fx_residual_usd
    from base_fx_invoices_agg as ref
        left join base_fx_invoices_agg as previous
            on ref.paid_month = dateadd(month, +1, previous.paid_month)
),

final as (
    select
        -- IDs
        -- Strings
        -- Numerics
        r.ref_fintech_revenue_usd as fintech_revenue_usd,
        r.ref_provider_variable_usd as provider_variable_usd,
        r.ref_fx_spread_usd as fx_spread_usd,
        r.ref_provider_fixed_usd as provider_fixed_usd,
        r.ref_not_paid_invoices_usd as not_paid_invoices_usd,
        r.ref_late_payment_fee_usd as late_payment_fee_usd,
        r.ref_refund_usd as refund_usd,

        r.previous_fintech_revenue_usd,
        r.previous_provider_variable_usd,
        r.previous_fx_spread_usd,
        r.previous_provider_fixed_usd,
        r.previous_not_paid_invoices_usd,
        r.previous_late_payment_fee_usd,
        r.previous_refund_usd,

        r.impact_provider_variable_usd,
        r.impact_fx_spread_usd,
        r.impact_provider_fixed_usd,
        r.impact_not_paid_invoices_usd,
        r.impact_refund_usd,
        r.impact_late_payment_fee_usd,
        r.rev_stream_residual_usd,

        g.ref_gmv_usd as gmv_usd,
        g.ref_fx_gmv_usd as fx_gmv_usd,
        g.ref_ratio_fx_gmv_usd as ratio_fx_gmv_usd,
        g.ref_ratio_fx_revenue_fx_gmv_usd as ratio_fx_revenue_fx_gmv_usd,

        g.previous_gmv_usd,
        g.previous_fx_gmv_usd,
        g.previous_ratio_fx_gmv_usd,
        g.previous_ratio_fx_revenue_fx_gmv_usd,
        g.revenue_diff_usd,

        g.hypothetical_ref_gmv_usd as hypothetical_gmv_usd,
        g.fx_impact_gmv_usd,
        g.fx_impact_fx_gmv_ratio_usd,
        g.fx_impact_revenue_fx_ratio_usd,
        g.fx_residual_usd,
        -- Booleans
        -- Dates
        r.ref_month as month,
        r.previous_month
        -- Timestamps
        -- Semi-structured data

    from rev_stream_diff as r
        left join gmv_bridge_diff as g
            on r.ref_month = g.ref_month
)

select *
from final
