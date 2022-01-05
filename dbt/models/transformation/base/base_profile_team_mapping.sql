{{ config(
    materialized = "incremental",
    schema = "base",
    tags = ["snapshot"],
    unique_key = "daily_key",
) }}

{%- if is_incremental() -%}

    {%- set date_query -%}
        select max(dbt_valid_from) from {{ this }}
    {% endset %}

    {%- set rollover_query -%}
        select iff(max(valid_to) < current_date(), true, false) from {{ this }}
    {% endset %}

    {%- if execute -%}
        {%- set date_result = run_query(date_query) -%}
        {%- set processing_date = date_result.columns[0].values()[0] -%}

        {%- set rollover_result = run_query(rollover_query) -%}
        {%- set rollover_run = rollover_result.columns[0].values()[0] -%}

        {{ log("Processing date: " ~ processing_date ~ " | Rollover run: " ~ rollover_run, True) }}
    {% endif %}

{% endif %}


with profiles_base as (
     select
        profile_id,
        team_id,
        'team_profile' as source,
        '2019-01-01'::date as valid_from,
        current_date() as valid_to,
        dbt_valid_from
    from {{ active_snapshot('team_profile_snapshot') }} 
    {% if is_incremental() %}
    where 
        dbt_valid_from >= '{{ processing_date }}'

        {% if rollover_run %}
            or dbt_valid_to is null
        {% endif %}
    {% endif %}

    union all
    select
        profile_id,
        ifnull(team_id, last_team_id) as team_id,
        'profile' as source,
        min(created_at::date) as valid_from,
        max(ifnull(dbt_valid_to::date, current_date())) as valid_to,
        max(dbt_valid_from) as dbt_valid_from
    from {{ ref('profile_snapshot') }} 
    where 
        ifnull(team_id, last_team_id) is not null
        and deleted_at is null
        and _fivetran_deleted = false 
        
    {% if is_incremental() %}
        and ( 
        {% if rollover_run %}
            dbt_valid_to is null or
        {% endif %}

        dbt_valid_from >= '{{ processing_date }}')
    {% endif %}
    group by 1, 2

    union all
    select
        contractor_profile_id, 
        team_id,
        'contract_contractor' as source,
        min(created_at::date) as valid_from,
        max(ifnull(dbt_valid_to::date, current_date())) as valid_to,
        max(dbt_valid_from) as dbt_valid_from
    from 
        {{ ref('contract_snapshot') }}
    where
        contractor_profile_id is not null
        and team_id is not null
        and deleted_at is null
        and _fivetran_deleted = false 

    {% if is_incremental() %}
        and ( 
        {% if rollover_run %}
            deleted_at is null or
        {% endif %}

        dbt_valid_from >= '{{ processing_date }}')
    {% endif %}
    group by 1, 2

    union all
    select
        client_profile_id, 
        team_id,
        'contract_client' as source,
        min(created_at::date) as valid_from,
        max(ifnull(dbt_valid_to::date, current_date())) as valid_to,
        max(dbt_valid_from) as dbt_valid_from
    from {{ ref('contract_snapshot') }}
    where 
        client_profile_id is not null 
        and team_id is not null
        and deleted_at is null
        and _fivetran_deleted = false 

    {% if is_incremental() %}
        and ( 
        {% if rollover_run %}
            deleted_at is null or
        {% endif %}

        dbt_valid_from >= '{{ processing_date }}')
    {% endif %}
    group by 1, 2
),

-- Make sure to take the min and max vals
profiles as (
    select
        profile_id,
        team_id,
        listagg(source, ', ') as sources,
        min(valid_from) as valid_from,
        max(valid_to) as valid_to,
        max(dbt_valid_from) as dbt_valid_from
    from profiles_base
    group by 1, 2
)


select
    d.date,
    p.profile_id,
    p.team_id,
    p.sources,
    p.valid_from,
    p.valid_to,
    p.dbt_valid_from,
    count(*) over (partition by d.date, p.profile_id order by p.profile_id) as team_count,
    {{ dbt_utils.surrogate_key(['d.date', 'p.profile_id', 'p.team_id']) }} as daily_key
from
    profiles p
    join {{ ref('dim_date') }} d
        on p.valid_from <= d.date
        and p.valid_to > d.date
{% if is_incremental() %}
where not exists (select 1 as v from {{ this }} t where t.daily_key = {{ dbt_utils.surrogate_key(['d.date', 'p.profile_id', 'p.team_id']) }})
{% endif %}
