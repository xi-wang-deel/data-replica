-- stg_api_calcom_deel__bookings_v2

{{ config(
    materialized = 'table',
    schema = 'calcom',
    tags = ['daily']
) }}
-- Materialized as a table to handle duplicate records from the source.
-- Deduplication is performed using a QUALIFY clause in this staging model,
-- which requires row-level filtering not efficiently supported in views.
-- Persisting as a table ensures consistent results and better performance for downstream models.

with cleaned as (
    select
        *,
        try_parse_json(replace(replace(hosts, 'None', 'null'), 'unknown', 'null')) as parsed_hosts,
        try_parse_json(replace(replace(attendees, 'None', 'null'), 'unknown', 'null')) as parsed_attendees,
        try_parse_json(bookingfieldsresponses) as parsed_responses,
        try_parse_json(metadata) as parsed_metadata,
        try_parse_json(guests) as parsed_guest_list,
        try_parse_json(rating) as parsed_booking_rating

    from {{ source('api', 'cal_bookings_v2') }}
),

final as (

    select
        -- IDs
        id as booking_id,
        uid as booking_uid,
        eventtypeid as event_id,
        try_cast(parsed_hosts[0]:id::string as int) as calcom_user_id,
        recurringbookinguid as recurring_booking_id,
        icsuid as ics_user_id,
        rescheduledfromuid as rescheduled_from_u_id,

        -- Strings
        title,
        description as additional_notes,
        initcap(status) as status,
        cancellationreason as cancellation_reason,
        cancelledbyemail as cancelled_by_email,
        rescheduledbyemail as rescheduled_by_email,
        reschedulingreason as reschedule_reason,
        parsed_hosts[0]:email::string as booking_host_email,
        parsed_hosts[0]:name::string as booking_host_name,
        meetingurl,
        parsed_responses:location:value::string as location,
        coalesce(
            parsed_responses:location:optionValue::string,
            parsed_metadata:videoCallUrl::string,
            meetingurl
        ) as location_details,
        case
            when position('deel.lightning.force.com' in parsed_responses ['salesforceopp']::string) > 0
                then regexp_substr(parsed_responses['salesforceopp']::string, 'Opportunity/([A-Za-z0-9]+)/view', 1, 1, 'e', 1)
            when position('deel--dealhub.' in parsed_responses ['salesforceopp']::string) > 0
                then regexp_substr(parsed_responses['salesforceopp']::string, 'opportunityId=([A-Za-z0-9]+)&isdtp=', 1, 1, 'e', 1)
        end as salesforce_opportunity_id,
        parsed_responses:probstatement::string as problem_statement,
        parsed_responses:expoutcome::string as expected_outcome,
        parse_json(eventtype):slug::string as event_type_slug,
        null as booking_team_name,  -- Placeholder

        -- Numerics
        duration,

        -- Booleans
        absenthost::boolean as is_host_absent,
        parsed_attendees[0]:absent::boolean as is_attendee_absent,

        -- Timestamps
        to_timestamp_tz(createdat) as created_at,
        to_timestamp_tz("START") as started_at,
        to_timestamp_tz(end) as ended_at,
        to_timestamp_tz(updatedat) as updated_at,
        _audit_created_date as audit_created_at,

        -- Semi-structured data
        parsed_attendees as attendees,
        parsed_hosts[0] as hosts,
        parsed_responses as responses,
        parsed_metadata as metadata,
        parsed_guest_list as guest_list,
        parsed_booking_rating as booking_rating

    from cleaned
    qualify row_number() over (partition by event_id, calcom_user_id, started_at, status order by created_at desc) = 1
)

select *
from final

