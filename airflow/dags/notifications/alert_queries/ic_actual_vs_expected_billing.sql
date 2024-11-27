select
    unique_key,
    month,
    organization_id,
    legal_entity_id,
    company_name,
    expected_revenue,
    actual_revenue,
    revenue_difference_previous_month,
    should_send_alert
from analytics.contracts.ic_actual_vs_expected_billing
where should_send_alert
