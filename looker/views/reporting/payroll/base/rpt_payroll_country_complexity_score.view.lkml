view: rpt_payroll_country_complexity_score {
    sql_table_name: 
    -- if dev -- dev_analytics.rpt_payroll.rpt_payroll_country_complexity_score
    -- if prod -- analytics.rpt_payroll.rpt_payroll_country_complexity_score
    ;;

    ##################
    #---VIEW ADMIN---#
    ##################

    #{

    ## Owner: Patricio Villanueva ;;
    ## Created date: 26/09/25;;
    ## Updated date: 26/09/25;;
    ## Description: Reporting model to present country complexity score ;;

    #}

    dimension: country_code {
        type: string
        sql: ${TABLE}.country_code ;;
    }

    dimension: tenure_in_month {
        type: number
        sql: ${TABLE}.tenure_in_month ;;
    }

    dimension: tenure_month_ranking {
        type: number
        sql: ${TABLE}.tenure_month_ranking ;;
    }

    dimension: country_tenure {
        type: number
        sql: ${TABLE}.country_tenure ;;
    }

    dimension: number_of_entities {
        type: number
        sql: ${TABLE}.number_of_entities ;;
    }

    dimension: n_entities_ranking {
        type: number
        sql: ${TABLE}.n_entities_ranking ;;
    }

    dimension: country_scale_complexity {
        type: number
        sql: ${TABLE}.country_scale_complexity ;;
    }
}