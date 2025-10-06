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
        and email not in ( -- remove users that are not associated with an individual CS user
            'revops.ps@deel.com',
            'success@deel.com',
            'no-reply@gainsightsite.com',
            'nicolas.ianni@deel.com',
            'noreply@salesforce.com'
        )
        and gs_user_id not in ( -- removal of duplicated users (causes duplications on email, todo: pending a migration from CS)
            '1P019XF2KPYLTZI3R02KB6VICV8QC2A7QBL5',
            '1P019XF2KPYLTZI3R0UHYCXAZPHSJRE7F19H',
            '1P019XF2KPYLTZI3R0E6GJL0MCUU3SORF11N',
            '1P019XF2KPYLTZI3R0KOWSZOCU4G41PGVS3W',
            '1P019XF2KPYLTZI3R0KOY3N79NS2JE4WRNJX',
            '1P019XF2KPYLTZI3R09WEB6SLBWN34HSYSO9', -- todo: temporary remove one of V.B. duplicated accounts
            '1P019XF2KPYLTZI3R0OJLYZZXD68D0N4SNOH',
            '1P019XF2KPYLTZI3R02BYDNA8BQZUF7UEM5S'
        )
    qualify
        row_number() over (partition by sf_user_id order by case when gs_user_id is not null then 1 else 2 end) = 1
        or sf_user_id is null
)

select *
from final
