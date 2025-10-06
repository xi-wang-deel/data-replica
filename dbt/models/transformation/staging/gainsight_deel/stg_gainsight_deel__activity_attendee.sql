-- stg_gainsight_deel__activity_attendee.sql

{{
  config(
    materialized = 'view',
    schema = 'gainsight_deel',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- Primary Key
        _fivetran_id as activity_attendee_id,

        -- IDs
        relationship_person_gsid,
        internal_attendee_sfdc_id,
        external_attendee_gs_id,
        activity_id,
        company_person_gsid,
        internal_attendee_gs_id,
        associated_object_id,

        -- Strings
        attendee_type,
        email_address

    from {{ source('gainsight_customer_success', 'activity_attendee') }}
    where _fivetran_deleted = false
)

select *
from final
