-- int_ashby_candidates.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    schema = 'int_recruiting',
    tags = ['people','ashby']
  )
}}

with geo_location_base as ( -- base for Geo Location CTE
    select
        geo_location_id,
        parent_location_id,
        geo_location_type,
        geo_location_name
    from {{ ref('stg_ashby_deel__geo_locations') }}
),

geo_location as ( -- The Geo location of the candidates. Country, region and city
    select
        city_level.geo_location_id,
        city_level.geo_location_type,
        city_level.geo_location_name as city_name,
        region_level.geo_location_name as region_name,
        country_level.geo_location_name as country_name
    from
        geo_location_base as city_level
        left join geo_location_base as region_level on city_level.parent_location_id = region_level.geo_location_id
        left join geo_location_base as country_level on region_level.parent_location_id = country_level.geo_location_id
    where city_level.geo_location_type = 'City'

),

candidate_location as ( -- Get the last location a candidate provided
    select
        candidate_location_id,
        candidate_id,
        geo_location_id
    from {{ ref('stg_ashby_deel__candidates_location') }}
    where is_primary
    qualify row_number() over (partition by candidate_id order by candidate_location_updated_at desc) = 1
),

candidates_email as ( -- Gets the primary email address for each candidate
    select
        candidate_id,
        max_by(email_address, candidate_email_address_updated_at) as candidate_email_address -- even though using the is_primary flag 
    -- the same candidate can have more than 1 email

    from {{ ref('stg_ashby_deel__candidates_email_address') }}
    where is_primary
    group by all
),


sources as ( -- Brings the sources of the candidates
    select
        s.source_id,
        s.source_title,
        a.source_type_title,
        s.is_archived

    from
        {{ ref('stg_ashby_deel__sources') }} as s
        left join {{ ref('stg_ashby_deel__source_types') }} as a
            on s.source_type_id = a.source_type_id

),

final as (
    select
        cd.candidate_id,
        cd.candidate_name,
        ce.candidate_email_address,
        cd.linkedin_url,
        cd.last_company_name as candidate_last_company,
        cd.last_position_name as candidate_last_position,
        g.city_name as candidate_city_name,
        g.region_name as candidate_region_name,
        g.country_name as candidate_country_name,
        cd.origin,
        s.source_title,
        s.source_type_title,
        cd.has_open_applications,
        cd.candidate_data_created_at,
        cd.candidate_data_updated_at,
        cd.added_at

    from {{ ref('stg_ashby_deel__candidates_data') }} as cd
        left join candidate_location as cl
            on cd.candidate_id = cl.candidate_id
        left join geo_location as g
            on cl.geo_location_id = g.geo_location_id
        left join sources as s
            on cd.source_id = s.source_id
        left join candidates_email as ce
            on cd.candidate_id = ce.candidate_id
    where cd.lifecycle_stage = 'published' -- a lot of candidates are being created multiple times and set as draft. This will remove them
)

select * from final
