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
        eventtypeid as event_id,
        userid as calcom_user_id,

        -- Strings
        title,
        description as additional_notes,
        initcap(status) as status,
        user['email']::string as booking_host_email,
        user['name']::string as booking_host_name,
        responses['location']['value']::string as location,
        coalesce(responses['location']['optionValue']::string, metadata['videoCallUrl']::string) as location_details,
        case
            when position('deel.lightning.force.com' in responses ['salesforceopp']::string) > 0
                then
                    regexp_substr(responses['salesforceopp']::string, 'Opportunity/([A-Za-z0-9]+)/view', 1, 1, 'e', 1)
            when position('deel--dealhub.' in responses ['salesforceopp']::string) > 0 then
                regexp_substr(responses['salesforceopp']::string, 'opportunityId=([A-Za-z0-9]+)&isdtp=', 1, 1, 'e', 1)
        end as salesforce_opportunity_id,
        --     Set team name to null to prevent pipeline errors while calcom error fix is ongoing, once that's done the commented
        --     line below should be activated again
        null as booking_team_name,
        --         eventtype['team']['name']::string as booking_team_name,


        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        createdat as created_at,
        starttime as started_at,
        endtime as ended_at,

        -- Semi-structured data
        attendees,
        user,
        responses,
        metadata

    from {{ source('api', 'cal_bookings') }}

    --Certain event slots are 'double booked' keeping the latest booking_id for those cases
    qualify row_number() over (partition by event_id, calcom_user_id, started_at, status order by created_at desc) = 1
)

select *
from final
