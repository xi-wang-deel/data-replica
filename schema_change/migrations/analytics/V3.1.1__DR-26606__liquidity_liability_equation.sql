update analytics.rpt_treasury.rpt_treasury_liquidity_daily_history
set
    is_liabilities = iff(entity_name in (
        'EOR_MONTHLY_EXPECTED_PAYOUTS_USD',
        'GP_MONTHLY_EXPECTED_PAYOUTS_USD',
        'LIABILITIES_MONTHLY_EXPECTED_PAYOUTS_USD',
        'TMS_AP_USD_MONTHLY_AMOUNT_OUT',
        'IC_BALANCE_USD',
        'DEPOSIT_USD_RUNNING_BAL'
    ), true, false),
    is_liquidity_equation = iff(is_assets = true or is_liabilities = true, true, false)

where date between '2025-05-01' and '2025-07-25';
