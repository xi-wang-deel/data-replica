-- fact_daily_digest_content

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'platform',
    tags = ['daily', 'emails']
) }}

with email_content as (
    select
        aws_emails.email_id,
        lower(concat(
            coalesce(subgroup.value:summary:title::string, ''), ' ',
            coalesce(subgroup.value:summary:subtitle::string, ''), ' ',
            coalesce(subgroup.value:summary:afterTitle::string, '')
        )) as email_content,
        subgroup.value:summary:value as value_number
    from {{ ref('stg_aws_emails') }} as aws_emails,
        lateral flatten(input => email_data:cards),
        lateral flatten(input => value:subgroups) as subgroup
    where
        aws_emails.email_template_name in ('CLIENT_DAILY_DIGEST', 'DAILY_DIGEST')
),

final as (
    select distinct
        email_id,
        replace(
            replace(
                replace(
                    replace(
                        replace(
                            replace(
                                replace(
                                    replace(
                                        replace(
                                            replace(
                                                replace(
                                                    replace(
                                                        replace(email_content, 'workers', 'worker'),
                                                        'requests', 'request'
                                                    ),
                                                    'reports', 'report'
                                                ),
                                                'milestones', 'milestone'
                                            ),
                                            'entities', 'entity'
                                        ),
                                        'contracts', 'contract'
                                    ),
                                    'have', 'has'
                                ),
                                'are', 'is'
                            ),
                            'changes', 'change'
                        ),
                        'employees', 'employee'
                    ),
                    'deposits', 'deposit'
                ),
                'were', 'was'
            ),
            'require', 'requires'
        ) as email_content,
        value_number,
        {{ dbt_utils.generate_surrogate_key(['email_id', 'email_content']) }} as unique_key
    from
        email_content
)

select *
from
    final
