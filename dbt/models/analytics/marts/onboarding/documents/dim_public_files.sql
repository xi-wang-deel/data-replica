-- dim_public_files.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'onboarding',
    tags = ['hourly', 'product']
) }}

with file_base as (
    select
        p_files.*,
        regexp_substr(p_files.public_file_key, '^[^/]+') as process_type,
        -- this regex captures and returns all characters at the beginning of the string until the first "/" is encountered
        sv_files.deleted_by_id as sv_deleted_by_id,
        sv_files.deleted_at as sv_deleted_at
    from
        {{ ref('stg_deel_public__files') }} as p_files
        left join {{ ref('stg_deel_public__organization_secure_vault_files') }} as sv_files
            on p_files.file_id = sv_files.file_id
),

gp_msa_organization_id as (
    select
        *,
        split(split_part(public_file_key, '/', 2),'_')[0]::string as organization_id
        -- extracts GP organization id from msa's, numerals from first / to first _
    from file_base
    where process_type = 'msa'
),

other_organization_id as (
    select
        *,
        coalesce(
            try_cast(replace(regexp_substr(public_file_key, '/([^/]+)/'), '/', '') as int),
            regexp_substr(public_file_key, '\\d{6}')::int
        ) as organization_id
        -- the first regex extracts everything between the two /
    from file_base
    where process_type != 'msa'
),

final as (

    select
        file_id,
        organization_id,
        uploader_id,
        comment,
        content_type,
        public_file_key,
        original_file_name,
        uploader_type,
        process_type,
        updated_at,
        created_at,
        sv_deleted_by_id,
        sv_deleted_at
    from gp_msa_organization_id

    union all

        select
        file_id,
        organization_id,
        uploader_id,
        comment,
        content_type,
        public_file_key,
        original_file_name,
        uploader_type,
        process_type,
        updated_at,
        created_at,
        sv_deleted_by_id,
        sv_deleted_at
    from other_organization_id

)

select *
from final
