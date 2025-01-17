-- payments_alviere_payment_statements_limit

with final as (
    select distinct
      iff(ps.payment_method_type = 'push', money_received_at, paid_at) as payment_statement_paid_at,
      ps.invoice_id as payment_statement_id,
      ps.admin_dash_link as payment_statement_admin_link,
      ps.recipient_legal_entity_id,
      le.legal_entity_name as recipient_legal_entity_name,
      org.csm,
      ps.status as payment_statement_status,
      ps.payment_method,
      ps.payment_amount_usd,
      payment_statement_paid_at >= dateadd(hour, -3, current_timestamp) as is_new_record_appeared
    from analytics.core.dim_payment_statements as ps
    left join transformation.stg_deel_client_payments.stg_deel_client_payments__payment_statement_transactions as pst
        on ps.invoice_id = pst.payment_statement_id
    left join analytics.core.dim_organization as org
        on ps.organization_id = org.organization_id
    left join analytics.core.dim_legal_entity as le
        on ps.recipient_legal_entity_id = le.legal_entity_id
    where
        (ps.beneficiary_details['provider']::text = 'alviere'
            or ps.payment_method = 'alviere_ach'
            or (ps.payment_method = 'ach' and pst.payment_method_vendor_type = 'ALVIERE'))
        and ps.type != 'REFUND_STATEMENT'
        and ps.status in ('paid', 'processing')
        and ps.payment_amount_usd >= iff(ps.payment_method_type = 'push', 250000, 2500000)
    group by all
    order by payment_statement_paid_at desc)

select
    max(is_new_record_appeared) as is_new_record_appeared
from final
