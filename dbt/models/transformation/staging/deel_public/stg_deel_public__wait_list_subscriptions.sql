-- stg_deel_public__wait_list_subscriptions.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        id as wait_list_event_id,
        feature,
        profile_id,
        created_at,
        data['visa_country']::string as question_1_visa_needed_country,
        data['answer']::string as question_2_has_entity_in_country,
        data['number_of_people']::integer as question_3_number_of_people_for_visas,
        data,
        updated_at,
        _fivetran_deleted,
        _fivetran_synced
    from {{ source('deel_public', 'wait_list_subscriptions') }}
    where _fivetran_deleted = false
)

select *
from final
