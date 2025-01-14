{% snapshot managers_snapshot %}

{{
    config(
        target_database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
        target_schema = 'employees',
        unique_key = 'hris_profile_id',
        strategy = 'check',
        check_cols = ['manager_route'],
        tags = ['people']

    )
}}

    with hris_profiles as ( -- Get spine of all HRIS profile related to Deel Org ID
        select
            hp.hris_profile_id,
            manager_information.preferred_first_name as manager_first_name,
            manager_information.preferred_last_name as manager_last_name,
            manager_information.preferred_name as manager_preferred_name,
            manager_information.work_email as manager_work_email,
            manager_information.hris_profile_id as manager_hris_profile_id

        from {{ ref('stg_deel_public__hris_profiles') }} as hp
            left join {{ ref('stg_deel_public__hris_profile_static') }} as hps
                on hp.hris_profile_id = hps.hris_profile_id
            left join {{ ref('stg_deel_public__hris_profiles') }} as manager_information
                on hps.direct_manager_id = manager_information.hris_profile_id
        where hp.organization_id = 3536
    ),


    final as ( -- CTE to get information about the 1st manager all the way up to the CEO
        select
            hp1.*,
            {%- for i in range(2,11) %}
                hp{{ i }}.manager_preferred_name as manager_level_{{ i }},
                hp{{ i }}.manager_hris_profile_id as manager_level_{{ i }}_hris_profile_id,
            {%- endfor %}

            concat(
                hp1.manager_preferred_name
                {%- for i in range(2,11) %}
                , case when manager_level_{{ i }} is not null then concat(' / ', manager_level_{{ i }}) else '' end --noqa
            {%- endfor %}
            ) as manager_route

        from
            hris_profiles as hp1
            {%- for i in range(2,11) %}
                left join hris_profiles as hp{{ i }}
                    on hp{{ i-1 }}.manager_hris_profile_id = hp{{ i }}.hris_profile_id
                {%- endfor %}
    )

    select * from final

{% endsnapshot %}
