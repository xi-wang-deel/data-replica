include: "/looker/views/dbt_sales/base/rpt_order_form_line_items.view.lkml"

view: +rpt_order_form_line_items {

##################
#---VIEW ADMIN---#
##################

#{

## Owner:Thomas Chan ;;
## Created date: 2024-08-13;;
## Updated date: 2024-08-14;;
## Description: Order form line items, which includes Salesforce line items and synthetic Admin-only order form line items.;;

#}

##################
#---PARAMETERS---#
##################

#{ -- this enables to expand/collapse the code inside
#}

############
#---SETS---#
############

#{
#}

#########################
#---CUSTOM DIMENSIONS---#
#########################

#{
#}

##################
#--- MEASURES ---#
##################

#{
#}

############################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
############################################

#{
#}

}
