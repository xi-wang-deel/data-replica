-- fact_employee_payroll_cycles.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payroll',
    tags = ['hourly']
) }}

WITH all_payments AS (
  SELECT 
    epp.payroll_event_id, 
    pp.reference as package_ref, 
    pr.beneficiary_id as contract_oid, 
    pr.legal_entity_id, 
    pr.amount, 
    pr.status,
    pr.request_created_at
  FROM 
    {{ ref('stg_deel_employment__payout_packages') }} epp 
-- Do I need int_payout_packages or can I map epp directly to pr using epp.payout_package_id = pr.payout_package_id? 
    LEFT JOIN {{ ref('int_payout_packages') }} AS pp ON epp.payout_package_id = pp.reference 
    LEFT JOIN {{ ref('stg_deel_payments_admin__payment_requests') }} AS pr ON pp.payout_package_id = pr.payout_package_id 
-- Since this model is NOT GP specific, do I need these filters? 
--   WHERE 
--   pr.product = 'GLOBAL_PAYROLL' 
--   epp.payout_type = 'GP_SALARY'
), 
requests AS (
  SELECT 
    e.payroll_legal_entity_id, 
    e.payroll_event_id, 
    e.cycle_start_date, 
    e.cycle_end_date, 
    e.contract_oid, 
    c.contract_type_main AS contract_type, 
    ap.status AS payment_status, 
    ap.package_ref AS payment_package_ref,
    ap.request_created_at
  FROM 
    {{ ref('int_gp_employment_payroll_events_joined') }} e 
    LEFT JOIN {{ ref('dim_gp_entities') }} et ON e.payroll_legal_entity_id = et.payroll_legal_entity_id 
    LEFT JOIN {{ ref('int_contracts') }} c ON c.contract_oid = e.contract_oid 
    LEFT JOIN all_payments ap ON ap.payroll_event_id = e.payroll_event_id AND ap.contract_oid = e.contract_oid 
-- do I need payment method to be Deel? if not I can remove the join with dim_gp_entities
  WHERE 
    et.payment_method = 'DEEL'
) 
SELECT 
  * 
FROM 
  requests
