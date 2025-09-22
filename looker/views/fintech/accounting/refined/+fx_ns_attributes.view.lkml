include: "../base/fx_ns_attributes.view.lkml"
view: +fx_ns_attributes {

##################
#---VIEW ADMIN---#
##################

## Owner:'Mattia Bolognesi' ;;
## Created date:08/27/25;;
## Updated date:08/27/25;;


##################
#---PARAMETERS---#
##################

#{
#}


############
#---SETS---#
############

#{
#}


#########################
#---CUSTOM DIMENSIONS---#
#########################

dimension: upperbound {
    type: number
    group_label: "FX Rate Bounds"
    sql: CASE WHEN ${type} = 'bs' THEN NULL ELSE ROUND(${avg_exchange_rate} * 1.03, 6) END ;;
    description: "Upperbound of the FX rate (avg_exchange_rate * 1.03), null if type is 'bs'"
}

dimension: lowerbound {
    type: number
    sql: CASE WHEN ${type} = 'bs' THEN NULL ELSE ROUND(${avg_exchange_rate} * 0.97, 6) END ;;
    group_label: "FX Rate Bounds"
    description: "Lowerbound of the FX rate (avg_exchange_rate * 0.97), null if type is 'bs'"
}
#}

}