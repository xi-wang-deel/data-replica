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
    createdat as created_at,
    deletedat as deleted_at,
    updatedat as updated_at

from {{ source('deel_eor_experience', 'taxreductionrule') }}
where _fivetran_deleted = false
