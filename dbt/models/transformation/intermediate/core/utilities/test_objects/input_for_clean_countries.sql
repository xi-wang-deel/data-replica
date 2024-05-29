{{ config(
    materialized = "table",
    schema = "cleaning_inputs",
    tags = ["adhoc"]
) }}

with dim_country_input as (
    select
        name as map_from,
        alpha_2 as map_to
    from {{ ref('dim_country') }}
    union all
    select
        webflow_name,
        alpha_2
    from {{ ref('dim_country') }}
    union all
    select
        official_name,
        alpha_2
    from {{ ref('dim_country') }}
    union all
    select
        common_name,
        alpha_2
    from {{ ref('dim_country') }}
),

cities_input as (
    select
        wc.city as map_from,
        wc.iso2 as map_to
    from
        {{ ref('worldcities') }} wc
        left join dim_country_input dci on lower(dci.map_from) = lower(wc.city)
    where
        dci.map_from is null
    qualify
        row_number() over (partition by wc.city order by wc.population desc) = 1
),

random_input as (
    select
        'Bogotá Colombia' as map_from,
        'CO' as map_to
    union all
    select
        'CDMX' as map_from,
        'MX' as map_to
    union all
    select
        'Cote d’Ivoire' as map_from,
        'CI' as map_to
    union all
    select
        'C?te d?Ivoire' as map_from,
        'CI' as map_to
    union all
    select
        'CÃ´te d''Ivoire' as map_from,
        'CI' as map_to
    union all
    select
        'Deutschland' as map_from,
        'DE' as map_to
    union all
    select
        'Democratic Republic of the Congo' as map_from,
        'CG' as map_to
    union all
    select
        'El Paso, Texas' as map_from,
        'US' as map_to
    union all
    select
        'Greater Perth Area' as map_from,
        'AU' as map_to
    union all
    select
        'Greater Dusseldorf Area' as map_from,
        'DE' as map_to
    union all
    select
        'Guayaquil, Ecuador' as map_from,
        'EC' as map_to
    union all
    select
        'Healthnote Los angeles' as map_from,
        'US' as map_to
    union all
    select
        'Hong Kong SAR' as map_from,
        'HK' as map_to
    union all
    select
        'Jeju Island' as map_from,
        'KR' as map_to
    union all
    select
        'Kosovo' as map_from,
        'XK' as map_to
    union all
    select
        'Lao People’s Democratic Republic' as map_from,
        'LA' as map_to
    union all
    select
        'Macedonia (FYROM)' as map_from,
        'MK' as map_to
    union all
    select
        'Massachusetts' as map_from,
        'US' as map_to
    union all
    select
        'Mauricius' as map_from,
        'MU' as map_to
    union all
    select
        'Macedonia, the former Yugoslav Republic of' as map_from,
        'MK' as map_to
    union all
    select
        'México' as map_from,
        'MX' as map_to
    union all
    select
        'Montego Bay Jamaica' as map_from,
        'JM' as map_to
    union all
    select
        'Myanmar (Burma)' as map_from,
        'MM' as map_to
    union all
    select
        'NAPA, CA' as map_from,
        'US' as map_to
    union all
    select
        'Phoenix,USA' as map_from,
        'US' as map_to
    union all
    select
        'Reunion' as map_from,
        'RE' as map_to
    union all
    select
        'Républica Dominicana' as map_from,
        'DO' as map_to
    union all
    select
        'Santiago, Chile' as map_from,
        'CL' as map_to
    union all
    select
        'SF' as map_from,
        'US' as map_to
    union all
    select
        'Santiago de Chile' as map_from,
        'CL' as map_to
    union all
    select
        'San Antonio, TX' as map_from,
        'US' as map_to
    union all
    select
        'Stockholm Metropolitan Area' as map_from,
        'SE' as map_to
    union all
    select
        'Swaziland' as map_from,
        'CH' as map_to
    union all
    select
        'Syria' as map_from,
        'SY' as map_to
    union all
    select
        'St John''s, Newfoundland, Canada' as map_from,
        'CA' as map_to
    union all
    select
        'The United States' as map_from,
        'US' as map_to
    union all
    select
        'Toronto, Canada' as map_from,
        'CA' as map_to
    union all
    select
        'usa' as map_from,
        'US' as map_to
    union all
    select
        'USA' as map_from,
        'US' as map_to
    union all
    select
        'UAE' as map_from,
        'AE' as map_to
    union all
    select
        'U.S. Virgin Islands' as map_from,
        'VI' as map_to
    union all
    select
        'Virgin Islands (British)' as map_from,
        'VG' as map_to
),

final_dataset as (
    select
        map_from,
        map_to
    from dim_country_input union all
    select
        map_from,
        map_to
    from cities_input union all
    select
        map_from,
        map_to
    from random_input
)

select distinct
    lower(map_from) as map_from,
    map_to
from final_dataset
where
    map_from is not null
    and map_to is not null
order by 2