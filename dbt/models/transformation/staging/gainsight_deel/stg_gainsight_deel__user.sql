-- stg_gainsight_deel__user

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
        gsid as gs_user_id,
        sfdc_user_id as sf_user_id,
        manager as gs_manager_id,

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
        calendar_link_gc as calendar_link,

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
        and email not in ('revops.ps@deel.com', 'success@deel.com') -- remove users that are not associated with an individual CS user
    qualify row_number() over (partition by email order by created_at desc) = 1 -- ensure only latest record per user is retrieved
)

select *
from final
