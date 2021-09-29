{{config(
    materialized = "table",
    schema = "postgres_rds",
    tags = ["postgres_rds"]
)}}

select 
    eor.id as id,
    eor.userid as profile_id,
    eor.teamid as team_id,
    eor.eortaxdataid as eor_taxdata_id,
    coalesce(eor.healthproviderid, ehp.health_provider_id) as health_provider_id,
    eor.country,
    eor.quotecurrency as quote_currency,
    eor.managementcommission as management_comission,
    eor.paymentdueday as payment_due_day,
    eor.isaffiliate as is_affiliate,
    eor.isdeel as is_deel,
    eor.depositaccrualenabled as is_deposit_accrual_enabled,
    eor.enabled as is_enabled,
    eor.internal as is_internal,
    eor.healthinsurance as has_health_insurance,
    eor.workvisa as has_work_visa
from 
    {{ source('postgres_rds_public', 'eors') }} eor
    left join {{ source('postgres_rds_public', 'eor_health_providers') }} ehp
        on ehp.eor_id = eor.id
        and ehp._fivetran_deleted is null
