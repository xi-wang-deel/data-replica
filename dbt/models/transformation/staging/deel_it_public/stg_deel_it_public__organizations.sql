-- stg_deel_it_public__organizations

{{
  config(
    materialized = 'view',
    schema = 'deel_it_public',
    tags = ['bi_daily']
  )
}}

with final as (

    select
        id,
        deel_uuid,
        deel_it_ready,
        deel_last_updated_at,
        id_deprecated,
        created_at,
        cast(name as varchar) as name,
        status,
        customer_since,
        cast(type as varchar) as organization_type,
        partner_organization_id,
        currency,
        mdm_enabled,
        mdm_count,
        mdm_fee_amount,
        mdm_fee_currency,
        device_config_required,
        laptop_config_fee_amount,
        laptop_config_fee_currency,
        credit_limit_amount,
        credit_limit_currency,
        auto_approvals,
        welcome_packs_enabled,
        service_desk_enabled,
        default_payment_type,
        is_self_sign_up,
        size,
        host_agent_enabled,
        rental_cancellation_discount,
        byod_activation_fee_amount,
        byod_activation_fee_currency,
        byod_storage_fee_amount,
        byod_storage_fee_currency
    from {{ source('deelit_public_stream', 'organizations') }}
    --Remove deleted rows
    where "_meta/op" != 'd'

)

select *
from final
