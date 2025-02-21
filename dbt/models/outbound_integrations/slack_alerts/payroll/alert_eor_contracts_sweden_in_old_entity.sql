-- alert_eor_contracts_sweden_in_old_entity.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'slack_alerts',
    tags = ['slack_alerts']
) }}

with by_entity as (
    select
        client_legal_entity_id,
        company_name as organization_name,
        count(distinct case when eor_legal_entity_id = '175338' then contract_oid end) as count_new_contracts,
        count(distinct case when eor_legal_entity_id = '27679' then contract_oid end) as count_old_contracts

    from {{ ref('dim_eor_contracts') }}
    where status not in ('cancelled', 'user_cancelled')
    group by all
),

filter_clients as (
    select * from by_entity
    where count_new_contracts > 0 and count_old_contracts > 0
)

select
    c.contract_oid,
    c.contract_id,
    c.eor_contract_id,
    c.eor_id,
    c.created_at,
    c.status,
    c.eor_legal_entity_id,
    c.company_name as organization_name,
    c.client_legal_entity_id,
    case
        when c.eor_legal_entity_id = '175338' then 'new'
        when c.eor_legal_entity_id = '27679' then 'old'
    end as entity_type

from {{ ref('dim_eor_contracts') }} as c
    inner join filter_clients
        on c.client_legal_entity_id = filter_clients.client_legal_entity_id
where
    c.eor_legal_entity_id in ('27679')
    and c.status not in ('cancelled', 'user_cancelled', 'waiting_for_client_sign', 'rejected')
order by c.client_legal_entity_id, c.company_name, c.created_at, entity_type
