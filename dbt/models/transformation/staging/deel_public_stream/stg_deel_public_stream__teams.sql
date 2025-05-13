-- stg_deel_public_stream__teams

{{
  config(
    materialized = 'view',
    schema = 'deel_public_stream',
    tags = ['ddd_source', 'estuary_staging']
  )
}}

with final as (
    select
        -- Primary Key
        id as team_id,

        -- IDs
        organizationid,
        public_id,
        companyid,
        debuglegalentityid,
        ownerid,
        archiver_id,

        -- Strings
        generalledgeraccount,
        country,
        "_meta/op" as meta_op,
        picurl,
        massapprove,
        name,

        -- Numerics
        deelfeepercent,
        invoicereviewdays,
        approvesrequired,

        -- Booleans
        isautopayenabled,
        is_hris_approve_enabled,
        isdeelshield,

        -- Dates

        -- Timestamps

        -- Semi-structured data

        external_metadata,
        company,

        -- Other
        createdat,
        massapprovelockedat,
        flow_published_at,
        deletedat,
        archived_at,
        updatedat

    from {{ source('deel_public_stream', 'teams_live') }}
    where meta_op != 'd'
)

select *
from final
