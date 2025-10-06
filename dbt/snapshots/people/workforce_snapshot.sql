{% snapshot workforce_snapshot %}

{{
    config(
        target_database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
        target_schema = 'employees',
        unique_key = 'deel_people_id',
        strategy = 'check',
        check_cols = 'all',
        tags = ['people']

    )
}}

    with final as (
        select
            deel_people_id,
            job_title,
            job_level,
            job_profile,
            manager_email_route,
            department_route,
            base_annual_compensation,
            base_pay_currency,
            on_target_commission,
            commission_currency,
            target_annual_bonus,
            bonus_currency
        from {{ ref('dim_deel_employees_hris_cleaned') }}
    )

    select * from final

{% endsnapshot %}
