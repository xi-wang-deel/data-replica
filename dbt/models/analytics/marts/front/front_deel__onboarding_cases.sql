-- front_deel__onboarding_cases.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'front',
    tags = ['front']
) }}

with messages as (
    select
        *,
        row_number() over (partition by onboarding_case_id order by onboarding_case_recipient_email) as onboarding_case_rank
    from {{ ref('int_front_deel__messages') }}

    where onboarding_case_id is not null

    qualify onboarding_case_rank = 1
),

final as (
    select

        onboarding_case_id,
        first_message_in_onboarding_case_id,
        last_message_in_onboarding_case_id,
        onboarding_case_recipient_email,
        {{ datediff_hours_excluding_weekends('first_message_in_onboarding_case_created_at', 'last_message_in_onboarding_case_created_at') }}
            as business_hours_onboarding_case_open_to_closed,
        iff(last_message_in_onboarding_case_created_at is not null, true, false) as is_onboarding_case_closed,
        first_message_in_onboarding_case_created_at as onboarding_case_opened_at,
        last_message_in_onboarding_case_created_at as onboarding_case_closed_at,
        count(distinct iff(message_direction = 'inbound', message_id, null)) as inbound_message_count,
        count(distinct iff(message_direction = 'outbound', message_id, null)) as outbound_message_count

    from
        messages

    group by
        onboarding_case_id,
        first_message_in_onboarding_case_id,
        last_message_in_onboarding_case_id,
        onboarding_case_recipient_email,
        business_hours_onboarding_case_open_to_closed,
        is_onboarding_case_closed,
        onboarding_case_opened_at,
        onboarding_case_closed_at
)

select *
from final
