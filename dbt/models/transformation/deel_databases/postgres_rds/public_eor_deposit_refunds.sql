{{config(
    materialized = "table",
    schema = "postgres_rds",
    tags = ["postgres_rds"]
)}}

select 
    ecdr.id,
    ecdr.eor_contract_id,
    ecdr.deposit_id,
    ecdr.deposit_accrual_id,
    ecdrr.hourly_report_id,
    ecdr.created_at,
    ecdr.updated_at,
    ecdr.refunded_at,
    ecdr.months_accrued,
    ecdr.months_refunded,
    ecdr.amount_refunded
from 
    {{ source('postgres_rds_public', 'eor_contract_deposit_refunds') }} ecdr
    left join {{ source('postgres_rds_public', 'eor_contract_deposit_refund_reports') }} ecdrr
        on ecdrr.eor_contract_deposit_refund_id = ecdr.id
where ecdr.deleted_at is null
