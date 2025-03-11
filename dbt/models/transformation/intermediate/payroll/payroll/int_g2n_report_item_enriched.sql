-- int_g2n_report_item_enriched.sql

{{
  config(
    materialized = 'table',
    unique_key = 'g2n_report_item_id',
    schema = 'payroll',
    tags = ['hourly']
  )
}}

with stg_g2n_report_items as (
    select
        g2ni.*,
        trim(replace(g2ni.data['Contract id']::text, 'Deel-', '')) as contract_oid
    from {{ ref('stg_deel_public__g2n_report_items') }} as g2ni
        inner join {{ ref('stg_deel_public__g2n_report') }} as g2n
            on g2ni.g2n_report_id = g2n.g2n_report_id
    where g2n.g2n_deleted_at is null
),

coalesce_id_fields as (
    select
        ri.g2n_report_item_id,
        ri.g2n_report_id,
        /* Some records do not have a contract ID in the g2n data. Coalesce to obtain the contract model */
        coalesce(ri.contract_id::int, id.contract_id::int)::string as contract_id,
        /*
            Some records have contract OID wrong in g2n data eg with all letters in upper case.
            The SOT is the contract model when contract ID is not null. When it is null, the source will be the G2N
        */
        coalesce(oid.contract_oid, ri.contract_oid) as contract_oid,
        ri.created_at,
        ri.updated_at,
        ri.fivetran_synced_at,
        ri.data
    from stg_g2n_report_items as ri
        -- cannot be inner join because some records don't have contract_id but they are still valid records
        left join {{ ref('int_contracts') }} as oid
            on ri.contract_id = oid.contract_id
        -- cannot be inner join because some records don't have contract oid or the format is wrong, eg in upper case
        left join {{ ref('int_contracts') }} as id
            on ri.contract_oid = id.contract_oid
),

final as (
    select
        -- IDs
        cif.g2n_report_item_id,
        cif.g2n_report_id,
        cif.contract_id,
        cif.contract_oid,

        -- Strings

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        cif.created_at,
        cif.updated_at,
        cif.fivetran_synced_at,

        -- Semi-structured data
        cif.data

    from coalesce_id_fields as cif
        inner join {{ ref('int_contracts') }} as c
            on cif.contract_id = c.contract_id
)

select *
from final
