insert into transformation.deel_payments_admin.deel_payments_admin__payment_requests_snapshot
select
  REQUEST_ID,
  BENEFICIARY_ID,
  AMOUNT,
  CURRENCY,
  STATUS,
  MAX_ARRIVAL_TIME,
  PAYROLL_CYCLE_START,
  PAYROLL_CYCLE_END,
  CREATED_AT,
  UPDATED_AT,
  DELETED_AT,
  _FIVETRAN_DELETED,
  DBT_SCD_ID,
  DBT_UPDATED_AT,
  DBT_VALID_FROM,
  DBT_VALID_TO
from transformation.deel_payments_admin.payment_request_snapshot
;
