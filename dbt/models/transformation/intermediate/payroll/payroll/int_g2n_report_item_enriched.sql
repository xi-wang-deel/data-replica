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
        trim(replace(g2ni.data['Contract id']::text, 'Deel-', '')) as contract_oid,
        /* fields to be used in downstream join */
        split_part(g2ni.data['Employee Name']::text, ', ', 1) as last_name
    from {{ ref('stg_deel_public__g2n_report_items') }} as g2ni
        inner join {{ ref('stg_deel_public__g2n_report') }} as g2n
            on g2ni.g2n_report_id = g2n.g2n_report_id
    where g2n.g2n_deleted_at is null
),

int_contracts as (
    select
        int.contract_id::text as contract_id,
        int.contract_oid,
        stg.last_name
    from {{ ref('int_contracts') }} as int
        inner join {{ ref('stg_deel_public__contract') }} as stg
            on int.contract_id = stg.contract_id
),

/* getting the right CONTACT OID and ID for records
    where the contract OID in G2N report is in upper case
*/
contract_oid_in_upper_case as (
    select
        ri.g2n_report_item_id,
        c2.contract_id as upper_case__contract_id,
        c2.contract_oid as upper_case__contract_oid
    from stg_g2n_report_items as ri
        inner join int_contracts as c2
            on lower(ri.contract_oid) = c2.contract_oid
),

/*
    getting contract ID and OID for records where the original OID is in upper case
    and the right OID is a mix of upper and lower case.
    The name is a extra step validation to avoid getting the wrong OID since
    there are contracts with same letters but different combinations of upper and lower case
*/
contract_oid_in_mixed_case_type as (
    select
        ri.g2n_report_item_id,
        c.contract_id as mixed_case__contract_id,
        c.contract_oid as mixed_case__contract_oid
    from stg_g2n_report_items as ri
        inner join int_contracts as c
            on
                lower(ri.contract_oid) = lower(c.contract_oid)
                and ri.last_name = c.last_name
),

enrich_contract_id_oid as (
    select
        ri.g2n_report_item_id,
        coalesce(
            upper_oid.upper_case__contract_id,
            mixed_oid.mixed_case__contract_id,
            c.contract_id,
            ri.contract_id
        ) as contract_id,

        coalesce(
            upper_oid.upper_case__contract_oid,
            mixed_oid.mixed_case__contract_oid,
            ri.contract_oid
        ) as contract_oid

    from stg_g2n_report_items as ri
        -- getting the OID from records in upper case
        left join contract_oid_in_upper_case as upper_oid
            on ri.g2n_report_item_id = upper_oid.g2n_report_item_id
        -- getting the right contract ID and OID for cases with mixed letter cases in contract OID
        left join contract_oid_in_mixed_case_type as mixed_oid
            on ri.g2n_report_item_id = mixed_oid.g2n_report_item_id
        -- last step to obtain the contract ID
        left join int_contracts as c
            on ri.contract_oid = c.contract_oid
),

final as (
    select
        -- IDs
        ri.g2n_report_item_id,
        ri.g2n_report_id,
        eci.contract_id,
        eci.contract_oid,

        -- Strings

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        ri.created_at,
        ri.updated_at,
        ri.fivetran_synced_at,

        -- Semi-structured data
        ri.data

    from stg_g2n_report_items as ri
        left join enrich_contract_id_oid as eci
            on ri.g2n_report_item_id = eci.g2n_report_item_id
)

select *
from final
