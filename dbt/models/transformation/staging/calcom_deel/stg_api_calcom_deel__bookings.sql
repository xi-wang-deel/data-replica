-- stg_api_calcom_deel__bookings

{{ config(
    materialized = 'view',
    schema = 'calcom',
    tags = ['daily']
) }}

with final as (
    select

        -- IDs
        uid as booking_id,
        eventtypeid as event_type_id,
        userid as user_id,

        -- Strings
        title,
        description as additional_notes,
        initcap(status) as status,
        user['email']::string as booking_host_email,
        user['name']::string as booking_host_name,
        responses['location']['value']::string as location,
        coalesce(responses['location']['optionValue']::string, metadata['videoCallUrl']::string) as location_details,
        responses['salesforceopp']::string as salesforce_opportunity_id,
        eventtype['team']['name']::string as booking_team_name,


        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        starttime as started_at,
        endtime as ended_at,

        -- Semi-structured data
        attendees,
        user,
        responses,
        metadata

    from {{ source('api', 'cal_bookings') }}
)

select *
from final
