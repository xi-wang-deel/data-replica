{{ config(
    materialized = "table",
    schema = "base",
    tags = ["hourly", "snapshot"],
    unique_key = "daily_key",
) }}

-- TODO: Make into incremental | Also double check if this needss to be at the day level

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
        a.profile_id,
        a.team_id,
        'client' as profile_type,
        'team_profile' as source,
        '2019-01-01'::date as valid_from,
        current_date as valid_to
    from {{ active_snapshot('team_profile_snapshot') }} a
    where 
        not exists (select 1 from {{ ref('profile_snapshot') }} where team_id is not null and profile_id = a.profile_id)

    union all
    select
        p.profile_id,
        p.team_id,
        p.profile_type,
        'profile' as source,
        p.created_at::date as valid_from,
        coalesce(p.dbt_valid_to, p.deleted_at, iff(p._fivetran_deleted = true, p.dbt_valid_from, null), current_date)::date as valid_to
    from {{ ref('profile_snapshot') }} p
    where p.team_id is not null
    qualify
        ifnull(lag(profile_type) over (partition by p.profile_id order by dbt_valid_from), '') != ifnull(profile_type, '')

    union all
    select
        client_profile_id, 
        team_id,
        'client' as profile_type,
        'contract_client' as source,
        min(created_at::date) as valid_from,
        min(coalesce(dbt_valid_to, deleted_at, iff(_fivetran_deleted = true, dbt_valid_from, null), current_date)::date) as valid_to
    from {{ ref('contract_snapshot') }}
    where 
        client_profile_id is not null 
        and team_id is not null
    group by 1, 2

    union all
    select
        contractor_profile_id, 
        team_id,
        'contractor' as profile_type,
        'contract_contractor' as source,
        min(created_at::date) as valid_from,
        min(coalesce(dbt_valid_to, deleted_at, iff(_fivetran_deleted = true, dbt_valid_from, null), current_date)::date) as valid_to
    from {{ ref('contract_snapshot') }}
    where 
        contractor_profile_id is not null 
        and team_id is not null
    group by 1, 2
),

-- Make sure to take the min and max vals
profiles as (
    select
        profile_id,
        team_id,
        profile_type,
        listagg(source, ', ') as sources,
        min(valid_from) as valid_from,
        max(valid_to) as valid_to
    from profiles_base
    group by 1, 2, 3
)


select
    d.date,
    p.profile_id,
    p.team_id,
    p.profile_type,
    p.sources,
    p.valid_from,
    p.valid_to,
    count(*) over (partition by d.date, p.profile_id, p.profile_type order by p.profile_id) as team_count,
    {{ dbt_utils.surrogate_key(['d.date', 'p.profile_id', 'p.team_id', 'p.profile_type']) }} as daily_key
from
    profiles p
    join {{ ref('dim_date') }} d
        on p.valid_from <= d.date
        and p.valid_to > d.date
