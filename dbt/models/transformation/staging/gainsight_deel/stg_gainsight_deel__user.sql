-- stg_gainsight_deel__user.sql

{{
  config(
    materialized = 'view',
    schema = 'gainsight_deel',
    tags = ['gainsight']
  )
}}

with final as (
    select
        -- IDs
        gsid as user_id,
        sfdc_user_id as sf_user_id,
        manager as manager_id,

        -- Strings
        license_type,
        name,
        first_name,
        last_name,
        email,
        title,
        segment_gc as segment,
        department_gc as department,
        sub_department_gc as sub_department,

        -- Booleans
        is_active_user,
        is_super_admin,

        -- Dates
        created_date::date as created_date,

        -- Timestamps
        modified_date as updated_at,
        created_date as created_at,
        _fivetran_synced

    from {{ source('gainsight_customer_success', 'user') }}
    where
        _fivetran_deleted = false
        and is_active_user = true
    qualify row_number() over (partition by email order by created_at asc) = 1 -- this is added to remove errors downstream - we need to review with CS on user properties
)

select *
from final
