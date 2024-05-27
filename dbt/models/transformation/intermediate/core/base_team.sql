-- base_team.sql

{{ config(
    materialized = 'table',
    schema = 'base',
    tags = ['hourly'],
    unique_key = 'team_id',
) }}

-- Description:
-- Base table for pulling fields from the team snapshot.

with pivoted_saasfees as ( -- this could be moved to the analytics team table, or a separate base table
    select
        team_id,
        max(case when type = 'flat' then amount end) as amount_flat,
        max(case when type = 'free' then amount end) as amount_free,
        max(case when type = 'per_contract' then amount end) as amount_per_contract,
        max(case when type = 'per_equipment' then amount end) as amount_per_equipment
    from {{ ref('stg_deel_public__saas_fees') }}
    group by 1
),

final as (
    select
        te.team_id,
        te.company_id,
        te.organization_id,
        te.owner_id,
        te.name,
        to_varchar(te.company) as company,
        company['country']::string as team_countries_array,
        te.country,
        te.pic_url,
        te.deel_fee_percent,
        te.invoicereviewdays,
        te.is_auto_pay_enabled,
        te.is_deel_shield,
        pivotsaas.amount_flat,
        pivotsaas.amount_free,
        pivotsaas.amount_per_contract,
        pivotsaas.amount_per_equipment,
        te.is_hris_approve_enabled,
        te.created_at,
        te.updated_at
    from
        {{ ref('stg_deel_public__teams') }} te
        left join pivoted_saasfees pivotsaas
            on te.team_id = pivotsaas.team_id
)

select *
from final
