--stg_deel_eor_experience__tax_reduction_rules.sql
{{
  config(
    materialized = 'view',
    schema = 'deel_eor_experience',
    tags = ['hourly']
  )
}}

select

    -- primary key
    id as tax_reduction_rule_id,

    -- Strings
    country,
    moreinfourl as more_info_url,
    notificationemail as notification_email,

    -- Numerics
    percentage,
    customerfee as customer_fee,

    -- Booleans
    enabled as is_enabled,
    needs_employee_confirmation as is_employee_confirmation_needed,

    -- Dates
    -- Timestamps
    createdat::timestamp_ntz as created_at,
    -- removed from source
    null::timestamp_ntz as deleted_at,
    updatedat::timestamp_ntz as updated_at

from {{ source('deel_eor_experience_stream', 'taxreductionrule') }}
where "_meta/op" != 'd'
