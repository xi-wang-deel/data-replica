{{ config(
    materialized = 'incremental',
    transient = false,
    schema = 'core',
    tags = ["hourly", "snapshot"],
    unique_key = "daily_key",
) }}

{%- if is_incremental() -%}

    {%- set date_query -%}
        select max(updated_at) from {{ this }}
    {% endset %}

    {%- set rollover_query -%}
        select iff(max(valid_to) < current_date(), true, false) from {{ this }}
    {% endset %}

    {%- if execute -%}
        {%- set date_result = run_query(date_query) -%}
        {%- set processing_date = date_result.columns[0].values()[0] -%}

        {%- set rollover_result = run_query(rollover_query) -%}
        {%- set rollover_run = rollover_result.columns[0].values()[0] -%}

        {{ log("Profile team mapping | Processing date: " ~ processing_date ~ " | Rollover run: " ~ rollover_run, True) }}
    {% endif %}

{% endif %}


with profiles_base as (
     select
        a.profile_id,
        a.team_id,
        'client' as profile_type,
        'team_profile' as source,
        a.dbt_valid_from::date as valid_from,
        coalesce(iff(a._fivetran_deleted = true, a.dbt_valid_from, null), a.dbt_valid_to, current_date)::date as valid_to,
        iff(a._fivetran_deleted = true, a._fivetran_synced, null) as deleted_at
    from {{ ref('team_profile_snapshot') }} a
    where 
        not exists (select 1 from {{ ref('deel_public__profile_snapshot') }} where dbt_valid_to is null and personal_team is not null and id = a.profile_id and personal_team = a.team_id)
        and a.dbt_valid_from = (select max(dbt_valid_from) from {{ ref('team_profile_snapshot') }} where profile_id = a.profile_id and team_id = a.team_id and dbt_valid_from::date = a.dbt_valid_from::date)
        {% if is_incremental() %}
        and a.dbt_valid_from::date >= '{{ processing_date }}'
        {% endif %}

    union all
    select
        p.id as profile_id,
        p.personal_team as team_id,
        p.profile_type,
        'profile' as source,

        {% if is_incremental() %}
        p.dbt_valid_from::timestamp_tz as valid_from, -- need to convert to timestamp with timezone to align with other snapshots (dbt changed default formatting for snapshot auto generated columns.)
        {% else %}
        iff(p.dbt_valid_from = min(p.dbt_valid_from) over (partition by p.id order by p.dbt_valid_from), p.created_at, p.dbt_valid_from)::date as valid_from,
        {% endif %}

        coalesce(p.deleted_at, iff(p._fivetran_deleted = true, p.dbt_valid_from, null), p.dbt_valid_to, current_date)::date as valid_to,
        iff(p._fivetran_deleted = true, p._fivetran_synced, p.deleted_at) as deleted_at
    from {{ ref('deel_public__profile_snapshot') }} p
    where 
        p.personal_team is not null
        and p.dbt_valid_from = (select max(dbt_valid_from) from {{ ref('deel_public__profile_snapshot') }} where id = p.id and dbt_valid_from::date = p.dbt_valid_from::date)
        {% if is_incremental() %}
        and p.dbt_valid_from::date >= '{{ processing_date }}'
        {% endif %}

    union all
    select
        c.client_profile_id, 
        c.team_id,
        'client' as profile_type,
        'contract_client' as source,

        {% if is_incremental() %}
        c.dbt_valid_from as valid_from,
        {% else %}
        iff(c.dbt_valid_from = min(c.dbt_valid_from) over (partition by c.client_profile_id order by c.dbt_valid_from), c.created_at, c.dbt_valid_from)::date as valid_from,
        {% endif %}
        
        coalesce(c.deleted_at, iff(c._fivetran_deleted = true, c.dbt_valid_from, null), c.dbt_valid_to, current_date)::date as valid_to,
        iff(c._fivetran_deleted = true, c._fivetran_synced, c.deleted_at) as deleted_at
    from {{ ref('contract_snapshot') }} c
    where 
        c.client_profile_id is not null 
        and c.team_id is not null
        and c.dbt_valid_from = (select max(dbt_valid_from) from {{ ref('contract_snapshot') }} where contract_id = c.contract_id and dbt_valid_from::date = c.dbt_valid_from::date)
        {% if is_incremental() %}
        and c.dbt_valid_from::date >= '{{ processing_date }}'
        {% endif %}

    union all
    select
        c.contractor_profile_id, 
        c.team_id,
        'contractor' as profile_type,
        'contract_contractor' as source,

        {% if is_incremental() %}
        c.dbt_valid_from as valid_from,
        {% else %}
        iff(c.dbt_valid_from = min(c.dbt_valid_from) over (partition by c.contractor_profile_id order by c.dbt_valid_from), c.created_at, c.dbt_valid_from)::date as valid_from,
        {% endif %}

        coalesce(c.deleted_at, iff(c._fivetran_deleted = true, c.dbt_valid_from, null), c.dbt_valid_to, current_date)::date as valid_to,
        iff(c._fivetran_deleted = true, c._fivetran_synced, c.deleted_at) as deleted_at
    from {{ ref('contract_snapshot') }} c
    where 
        c.contractor_profile_id is not null 
        and c.team_id is not null
        and c.dbt_valid_from = (select max(dbt_valid_from) from {{ ref('contract_snapshot') }} where contract_id = c.contract_id and dbt_valid_from::date = c.dbt_valid_from::date)
        {% if is_incremental() %}
        and c.dbt_valid_from::date >= '{{ processing_date }}'
        {% endif %}
),

rollover as (
    select 
        profile_id,
        team_id,
        profile_type,
        source,
        valid_from,
        iff(deleted_at is null, valid_to, valid_to - interval '1 day') as valid_to
    from profiles_base

    {%- if is_incremental() and rollover_run %}
    union all
    select
        t.profile_id,
        t.team_id,
        t.profile_type,
        t.sources,
        current_date - interval '1 day' as valid_from,
        current_date as valid_to
    from {{ this }} t
    where 
        t.valid_to = current_date - interval '1 day'
        and not exists (select 1 from profiles_base where profile_id = t.profile_id and team_id = t.team_id and profile_type = t.profile_type)
    {% endif %}
),

-- Make sure to take the max and min vals
profiles as (
    select
        profile_id,
        team_id,
        profile_type,
        listagg(distinct source, ', ') as sources,
        min(valid_from) as valid_from,
        max(valid_to) as valid_to,
        max(valid_from) as updated_at
    from rollover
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
    p.updated_at,
    count(*) over (partition by d.date, p.profile_id, p.profile_type order by p.profile_id) as team_count,
    {{ dbt_utils.generate_surrogate_key(['d.date', 'p.profile_id', 'p.team_id', 'p.profile_type']) }} as daily_key
from
    profiles p
    join {{ ref('int_date') }} d
        on d.date between p.valid_from and p.valid_to
