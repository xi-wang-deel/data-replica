-- front_deel__onboarding_cases.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'ops',
    tags = ['front'],
    enabled = false
) }}

with messages as (
    select
        *,
        -- surfacing only one recipient email per case but using first value as we still want to include all these messages in the counts in the final CTE
        first_value(onboarding_case_recipient_email)
            over (partition by onboarding_case_id order by onboarding_case_recipient_email)
            as first_value_onboarding_case_recipient_email
    from {{ ref('int_front_deel__messages') }}

    where onboarding_case_id is not null
),

final as (
    select

        onboarding_case_id,
        first_message_in_onboarding_case_id,
        last_message_in_onboarding_case_id,
        onboarding_case_visa_type,
        first_value_onboarding_case_recipient_email as onboarding_case_recipient_email,
        {{ datediff_hours_excluding_weekends('first_message_in_onboarding_case_created_at', 'last_message_in_onboarding_case_created_at') }}
            as business_hours_onboarding_case_open_to_closed,
        iff(last_message_in_onboarding_case_created_at is not null, true, false) as is_onboarding_case_closed,
        first_message_in_onboarding_case_created_at as onboarding_case_opened_at,
        last_message_in_onboarding_case_created_at as onboarding_case_closed_at,
        count(distinct iff(message_direction = 'inbound', message_id, null)) as inbound_message_count,
        count(distinct iff(message_direction = 'outbound', message_id, null)) as outbound_message_count

    from
        messages

            as {{ dbt_utils.group_by(n=9) }}
)

select *
from final
