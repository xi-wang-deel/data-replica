{{ config(
    materialized = "table",
    schema = "cleaning_inputs",
    tags = ["adhoc"]
) }}

with dim_country_input as (
    select name as map_from, ALPHA_2 as map_to from {{ref('dim_country')}} union all
    select webflow_name, ALPHA_2 from {{ref('dim_country')}} union all
    select OFFICIAL_NAME, ALPHA_2 from {{ref('dim_country')}} union all
    select COMMON_NAME, ALPHA_2 from {{ref('dim_country')}}
), cities_input as (
    select
        wc.city as map_from,
        wc.iso2 as map_to
    from
        {{ref('worldcities')}} wc
        left join dim_country_input dci on lower(dci.map_from) = lower(wc.city)
    where
        dci.map_from is null
    qualify
        row_number() over (partition by city order by population desc) = 1
), random_input as (
    select 'Bogotá Colombia' as map_from, 'CO' as map_to union all
    select 'CDMX', 'MX' union all
    select 'Cote d’Ivoire', 'CI' union all
    select 'C?te d?Ivoire', 'CI' union all
    select 'CÃ´te d''Ivoire', 'CI' union all
    select 'Deutschland', 'DE' union all
    select 'Democratic Republic of the Congo', 'CG' union all
    select 'El Paso, Texas', 'US' union all
    select 'Greater Perth Area', 'AU' union all
    select 'Greater Dusseldorf Area', 'DE' union all
    select 'Guayaquil, Ecuador', 'EC' union all
    select 'Healthnote Los angeles', 'US' union all
    select 'Hong Kong SAR', 'HK' union all
    select 'Jeju Island', 'KR' union all
    select 'Kosovo', 'XK' union all
    select 'Lao People’s Democratic Republic', 'LA' union all
    select 'Macedonia (FYROM)', 'MK' union all
    select 'Massachusetts', 'US' union all
    select 'Mauricius', 'MU' union all
    select 'Macedonia, the former Yugoslav Republic of', 'MK' union all
    select 'México', 'MX' union all
    select 'Montego Bay Jamaica', 'JM' union all
    select 'Myanmar (Burma)', 'MM' union all
    select 'NAPA, CA', 'US' union all
    select 'Phoenix,USA', 'US' union all
    select 'Reunion', 'RE' union all
    select 'Républica Dominicana', 'DO' union all
    select 'Santiago, Chile', 'CL' union all
    select 'SF', 'US' union all
    select 'Santiago de Chile', 'CL' union all
    select 'San Antonio, TX', 'US' union all
    select 'Stockholm Metropolitan Area', 'SE' union all
    select 'Swaziland', 'CH' union all
    select 'Syria', 'SY' union all
    select 'St John''s, Newfoundland, Canada', 'CA' union all
    select 'The United States', 'US' union all
    select 'Toronto, Canada', 'CA' union all
    select 'usa', 'US' union all
    select 'USA', 'US' union all
    select 'UAE', 'AE' union all
    select 'U.S. Virgin Islands', 'VI' union all
    select 'Virgin Islands (British)', 'VG'
), final_dataset as (
    select map_from, map_to from dim_country_input union all
    select map_from, map_to from cities_input union all
    select map_from, map_to from random_input
)

select distinct map_from, map_to
from final_dataset
where
    map_from is not null
    and map_to is not null
order by 2