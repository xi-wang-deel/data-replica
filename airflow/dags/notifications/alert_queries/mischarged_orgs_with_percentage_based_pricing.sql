    select
        legal_entity_id,
        organization_id,
        total_revenue_in_usd_previous_month,
        total_expected_revenue_in_usd_previous_month,
        revenue_difference_previous_month
    from analytics.dbt_payments.rpt_mischarged_fees_percentage_pricing
    where should_send_alert
