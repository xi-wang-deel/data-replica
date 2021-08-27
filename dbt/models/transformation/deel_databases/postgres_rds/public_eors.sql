{{config(
    materialized = "table",
    schema = "postgres_rds",
    tags = ["postgres_rds"]
)}}

select 
    id,
    userid as profile_id,
    teamid as team_id,
    eortaxdataid as eortaxdata_id,
    healthproviderid as health_provider_id,
    country,
    quotecurrency as quote_currency,
    managementcommission as management_comission,
    paymentdueday as payment_due_day,
    isaffiliate as is_affiliate,
    isdeel as is_deel,
    depositaccrualenabled as is_deposit_accrual_enabled,
    enabled as is_enabled,
    internal as is_internal,
    healthinsurance as has_health_insurance,
    workvisa as has_work_visa
from {{ source('postgres_rds_public', 'eors') }}
