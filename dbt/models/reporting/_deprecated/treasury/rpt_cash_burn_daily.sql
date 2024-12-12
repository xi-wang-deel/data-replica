-- rpt_cash_burn_daily

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    enabled = false,
    schema = 'treasury',
    tags = ['hourly']
) }}

with final as (
    select
        -- incoming
        date_trunc('day', created_at) as date,
        round(sum(tms_cashin_usd), 2) as total_cashin_usd_in,
        round(sum(deposit_usd_amount_in), 2) as deposit_usd_amount_in,
        round(
            sum(mobility_usd_amount_in)
            + sum(iff(cash_burn_type in ('mobility_in'), others_usd_amount_in, 0)),
            2
        ) as mobility_usd_amount_in,
        round(
            sum(eor_usd_amount_in)
            + sum(iff(cash_burn_type in ('eor_in'), others_usd_amount_in, 0)),
            2
        ) as eor_usd_amount_in,
        round(
            sum(contractor_usd_amount_in)
            + sum(iff(cash_burn_type in ('contractor_in'), others_usd_amount_in, 0)),
            2
        ) as contractor_usd_amount_in,
        round(
            sum(gp_usd_amount_in)
            + sum(iff(cash_burn_type in ('gp_in'), others_usd_amount_in, 0)),
            2
        ) as gp_usd_amount_in,
        round(
            sum(iff(cash_burn_type in ('eor_gp_ap_others_in'), others_usd_amount_in, 0)),
            2
        ) as tms_eor_gp_ap_others_amount_in,
        round(
            sum(iff(cash_burn_type in ('reversal_refund_in'), others_usd_amount_in, 0)),
            2
        ) as tms_reversal_refund_amount_in,
        round(
            sum(iff(cash_burn_type in ('not_reconciled_in'), others_usd_amount_in, 0)),
            2
        ) as tms_not_reconciled_usd_amount_in,
        round(
            sum(iff(cash_burn_type in ('null_deel_platform_type_in'), others_usd_amount_in, 0)),
            2
        ) as tms_null_deel_platform_type_usd_amount_in,
        round(
            sum(iff(cash_burn_type in ('cash_pooling_in'), others_usd_amount_in, 0)),
            2
        ) as tms_cash_pooling_and_wise_usd_amount_in,
        round(
            sum(iff(cash_burn_type in ('stock_option_in', 'stock_in'), others_usd_amount_in, 0)),
            2
        ) as tms_stock_option_usd_amount_in,
        round(
            sum(iff(cash_burn_type in ('intercompany_account_in'), others_usd_amount_in, 0)),
            2
        ) as tms_intercompany_interaccount_usd_amount_in,
        round(
            sum(iff(cash_burn_type in ('paygroup_in'), others_usd_amount_in, 0)),
            2
        ) as tms_paygroup_usd_amount_in,
        round(
            sum(iff(cash_burn_type in ('investments_in'), others_usd_amount_in, 0)),
            2
        ) as tms_investments_usd_amount_in,
        round(
            sum(iff(cash_burn_type in ('account_payable_in'), others_usd_amount_in, 0)),
            2
        ) as tms_ap_usd_amount_in,
        round(
            sum(iff(cash_burn_type in ('refund_in'), others_usd_amount_in, 0)),
            2
        ) as tms_refund_usd_amount_in,
        round(
            sum(iff(cash_burn_type in ('payroll_software_serv_in'), others_usd_amount_in, 0)),
            2
        ) as tms_payroll_software_serv_usd_amount_in,
        round(
            sum(others_usd_amount_in)
            - sum(iff(cash_burn_type in (
                'mobility_in',
                'eor_in',
                'contractor_in',
                'gp_in',
                'eor_gp_ap_others_in',
                'reversal_refund_in',
                'not_reconciled_in',
                'null_deel_platform_type_in',
                'cash_pooling_in',
                'stock_option_in',
                'stock_in',
                'intercompany_account_in',
                'paygroup_in',
                'investments_in',
                'account_payable_in',
                'refund_in',
                'payroll_software_serv_in'
            ), others_usd_amount_in, 0)), 2
        )
            as others_usd_amount_in,

        --outgoing
        round(sum(tms_cashout_usd), 2) as tms_cashout_usd,
        round(sum(ic_usd_amount_out), 2) as contractor_usd_amount_out,
        round(sum(eor_usd_amount_out), 2) as eor_usd_amount_out,
        round(sum(gp_usd_amount_out), 2) as gp_usd_amount_out,
        round(sum(mobility_usd_amount_out), 2) as mobility_usd_amount_out,

        round(sum(iff(cash_burn_type in ('tms_eor_gp_ap_others_out'), others_usd_amount_out, 0)), 2) as tms_eor_gp_ap_others_usd_amount_out,
        round(sum(iff(cash_burn_type in ('not_reconciled_out'), others_usd_amount_out, 0)), 2) as tms_not_reconciled_usd_amount_out,
        round(sum(iff(cash_burn_type in ('null_deel_platform_type_out'), others_usd_amount_out, 0)), 2) as tms_null_deel_platform_type_usd_amount_out,
        round(sum(iff(cash_burn_type in ('cash_pooling_out'), others_usd_amount_out, 0)), 2) as tms_cash_pooling_usd_amount_out,
        round(sum(iff(cash_burn_type in ('intercompany_account_out'), others_usd_amount_out, 0)), 2) as tms_intercompany_usd_amount_out,
        round(sum(iff(cash_burn_type in ('paygroup_out'), others_usd_amount_out, 0)), 2) as tms_paygroup_usd_amount_out,
        round(sum(iff(cash_burn_type in ('investments_out'), others_usd_amount_out, 0)), 2) as tms_investments_usd_amount_out,
        round(sum(iff(cash_burn_type in ('bank_fee_out'), others_usd_amount_out, 0)), 2) as tms_bank_fee_usd_amount_out,
        round(sum(iff(cash_burn_type in ('taxes_and_exp_out'), others_usd_amount_out, 0)), 2) as tms_taxes_and_exp_usd_amount_out,
        round(sum(iff(cash_burn_type in ('account_payable_out'), others_usd_amount_out, 0)), 2) as tms_ap_usd_amount_out,
        round(sum(iff(cash_burn_type in ('refund_out'), others_usd_amount_out, 0)), 2) as tms_refund_usd_amount_out,
        round(sum(iff(cash_burn_type in ('payroll_software_serv_out'), others_usd_amount_out, 0)), 2) as tms_payroll_software_serv_usd_amount_out,

        round(
            sum(others_usd_amount_out)
            - sum(iff(cash_burn_type in (
                'contractor_out',
                'tms_eor_gp_ap_others_out',
                'not_reconciled_out',
                'null_deel_platform_type_out',
                'cash_pooling_out',
                'intercompany_account_out',
                'paygroup_out',
                'investments_out',
                'bank_fee_out',
                'taxes_and_exp_out',
                'account_payable_out',
                'refund_out',
                'payroll_software_serv_out'
            ), others_usd_amount_out, 0)), 2
        )
            as others_usd_amount_out
    from {{ ref('tms_cash_classified') }}
    group by all
)

select * from final
