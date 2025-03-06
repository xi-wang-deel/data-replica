-- alert_test_query_output_to_message.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'slack_alerts',
    tags = ['slack_alerts'],
) }}

with users as (
    select 'U0665F70PL0' as slack_user_id
    union all
    select 'U03800LM7QD'
),

formatted_users as (
    select '<@' || slack_user_id || '> ' as slack_user_id
    from users
),

final as (
    select 'This alert will send the query output as is and is suitable for 1 row results.
    For instance, this example will send the last time `stg_jira_deel__user` wa updated and which users are updating it.
    The current values are `' || max(jal.audit_created_at) || '` is the last audit created date
    `' || listagg(distinct jal.audit_created_by) || '` is the users doing the audit.
    Please have a look. cc ' || listagg(distinct fu.slack_user_id) || '
    The actual query I am running is as simple as 
    ```select
        max(audit_created_at),
        listagg(distinct audit_created_by),
        listagg(distinct slack_user_id)
    from stg_jira_deel__user``` 
    But I am concatenating lots of text to make it a solid message.
    Notice that you can
        • send a bullet list
        • write your text multiple lines. The message will have the same structure.
        • you can `format_as_code_like_so`
        • you can tag users if your query returns a slack member IDs like this query. Notice the subquery to format it.
    The possibilities here are endless!'
    from {{ ref('stg_api__jira_audit_logs') }} as jal
        inner join formatted_users as fu
)

select *
from final
