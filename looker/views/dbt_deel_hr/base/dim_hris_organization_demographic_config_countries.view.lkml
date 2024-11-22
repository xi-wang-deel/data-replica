view: dim_hris_organization_demographic_config_countries {
  sql_table_name:
   -- if dev -- dev_analytics.deel_hr.dim_hris_organization_demographic_config_countries
   -- if prod -- analytics.deel_hr.dim_hris_organization_demographic_config_countries
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'LEONARDO RABAJOLI' ;;
## Created date:07/10/24;;
## Updated date:15/11/24;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

    dimension: hris_organization_demographic_config_country_id {
      type: string
      sql: ${TABLE}.hris_organization_demographic_config_country_id ;;
      primary_key: yes
      description: "Primary key"
    }

    dimension: hris_organization_demographic_config_id {
      type: number
      sql: ${TABLE}.hris_organization_demographic_config_id ;;
      description: "FK, one row per org per demographic field."
    }

    dimension: organization_id {
      type: number
      sql: ${TABLE}.organization_id ;;
      description: "Organization ID of the HRIS profile for which the demographic field was created"
    }

    dimension: demographic_option_type {
      type: string
      sql: ${TABLE}.demographic_option_type ;;
      description: "Demographic option type (gender, ethnicity, etc.) of the created demographic field."
    }

    dimension: country_status {
      type: string
      sql: ${TABLE}.country_status ;;
      description: "Marks whether the client manually included or excluded the country from the enablement of that demographic field."
    }

    dimension: country_code {
      type: string
      sql: ${TABLE}.country_code ;;
      description: "Country code of the hris profile."
    }

    dimension_group: created_at {
      type: time
      timeframes: [
        raw,
        time,
        date,
        week,
        month,
        quarter,
        year
      ]
      sql: ${TABLE}.created_at ;;
      description: ""
    }

    dimension_group: updated_at {
      type: time
      timeframes: [
        raw,
        time,
        date,
        week,
        month,
        quarter,
        year
      ]
      sql: ${TABLE}.updated_at ;;
      description: ""
    }

#}

##################
#---MEASURES---#
##################

#{

    measure: count {
      hidden: no
      type: count
    }


#}

  }
