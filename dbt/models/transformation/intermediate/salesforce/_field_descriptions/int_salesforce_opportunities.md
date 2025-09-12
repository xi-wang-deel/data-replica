# int_salesforce_opportunities

{% docs int_salesforce_opportunity_revenue__pipeline_arr_generated %}
The sum of sales' ARR forecasts for all opportunities, regardless of stage (pre-qualification excluded) 
{% enddocs %}

{% docs int_salesforce_opportunity_revenue__pipeline_arr_open %}
The sum of sales' ARR forecasts for opportunities that are not Closed
{% enddocs %}

{% docs int_salesforce_opportunity_revenue__realized_revenue %}
Revenue from the platform attributed to the opportunity. Cannot be higher than the sum of ARR forecast for the 
opportunity  
{% enddocs %}

{% docs int_salesforce_opportunities__estimated_sqo_arr_forecast %}
An estimate of Closed Won ARR based on historical SQO > Closed Won conversion rate (we use dates between 12 months ago 
and 4 months ago) multiplied by total pipeline generated
{% enddocs %}

{% docs deel_marketing_int_salesforce_opportunities__closed_won_date %}
The date an opportunity was Closed Won
{% enddocs %}

{% docs int_salesforce_opportunities__lifecycle_opportunity_type %}
Opportunity level information about what part of the customer's lifecycle the opportunity represents:
- New Business - Opportunity Type is 'New Business'
- Expansion - The account has had a previous opportunity with the same products as the line items in the current opportunity, but are not adding any new ones
- Cross-Sell - The account is adding on at least one new product that's not part of their previous opportunities
{% enddocs %}

{% docs int_salesforce_opportunities__is_superseding_quote %}
Flags if the order form is superseding the original one for the Account
{% enddocs %}

{% docs int_salesforce_opportunities__num_products %}
Number of primary products in total on all the opportunity's line items, excluding DHR
{% enddocs %}

{% docs int_salesforce_opportunities__is_multi_product %}
True if the opportunity's line items have more than one primary product, excluding DHR
{% enddocs %}

{% docs int_salesforce_opportunities__has_dhr %}
True if the opportunity has a dhr product on the opportunity_line_item
{% enddocs %}

{% docs int_salesforce_opportunities__has_quote %}
True if there is a quote connected to the opportunity, via opportunity_id
{% enddocs %}

{% docs int_salesforce_opportunities__opportunity_won_date %}
For order forms with deal_room_status = WON, the date that the order form was signed (fallback is opportunity_close_date)
For Closed Won opps without order forms, opportunity_close_date
{% enddocs %}

{% docs int_salesforce_opportunities__first_quote_approval_at %}
The first time the quote connected to the opportunity was approved
{% enddocs %}

{% docs int_salesforce_opportunities__last_quote_approval_at %}
The last time the quote connected to the opportunity was approved
{% enddocs %}

{% docs int_salesforce_opportunities__first_quote_approver %}
The first user who approved the quote connected to the opportunity
{% enddocs %}

{% docs int_salesforce_opportunities__last_quote_approver %}
The last user who approved the quote connected to the opportunity
{% enddocs %}

{% docs int_salesforce_opportunities__days_in_sqo %}
Number of days between the Sales Qualified Date and the Next Stage Date.
{% enddocs %}

{% docs int_salesforce_opportunities__days_in_evaluation %}
Number of days between the Evaluation Date and the Next Stage Date.
{% enddocs %}

{% docs int_salesforce_opportunities__days_in_proposal %}
Number of days between the Proposal / Negotiation Date and the Next Stage Date.
{% enddocs %}

{% docs int_salesforce_opportunities__days_in_mutual_agreement %}
Number of days between the Mutual Agreement Date and the Next Stage Date.
{% enddocs %}

{% docs int_salesforce_opportunities__days_in_onboarding %}
Number of days between the Onboarding Date and the Next Stage Date.
{% enddocs %}

{% docs int_salesforce_opportunities__is_winn_ai_opp %}
Boolean Field to determine if the opp is being enriched by WINN.AI
{% enddocs %}

{% docs int_salesforce_opportunities__closed_won_arr_ratio_last_month %}
For estimated ARR calculation - the closed won ARR for opportunities in the same group in the last month
{% enddocs %}

{% docs int_salesforce_opportunities__closed_arr_last_month %}
For estimated ARR calculation - the closed ARR for opportunities in the same group in the last month
{% enddocs %}

{% docs int_salesforce_opportunities__closed_won_arr_last_month %}
For estimated ARR calculation - the closed ARR ratio for opportunities in the same group in the last month
{% enddocs %}

{% docs int_salesforce_opportunities__estimated_arr_category %}
The category the opportunity falls under for estimated ARR calculation, based on opportunity type, deal size <> $3000, whether it has GP
{% enddocs %}

{% docs int_salesforce_opportunities__prepaid_billing_client_contract_ids %}
A string list of all contract ids and status on an order form
{% enddocs %}

{% docs int_salesforce_opportunities__prepaid_billing_organization_ids %}
List of all organization ids associated with the contract
{% enddocs %}

{% docs int_salesforce_opportunities__prepaid_billing_organization_id %}
Singular organization_id picked based on the contract with the greatest total_order_cost, prioritizing contracts that are not cancelled or terminated
{% enddocs %}

{% docs int_salesforce_opportunities__original_opportunity_id %}
The opportunity id of the superseded order form or renewed opportunity
{% enddocs %}

{% docs int_salesforce_opportunities__superseded_opportunity_id %}
The opportunity id that was superseded by this opportunity
{% enddocs %}

{% docs int_salesforce_opportunities__prepaid_billing_client_contract_ids_array %}
An array of all distinct contract ids on an order form
{% enddocs %}

{% docs int_salesforce_opportunities__prepaid_billing_organization_ids_array %}
An array of all organization ids associated with the contract
{% enddocs %}

{% docs int_salesforce_opportunities__win_probability %}
Probability of winning the opportunity based on current stage
{% enddocs %}

{% docs int_salesforce_opportunities__is_created_from_prospect %}
True if the opportunity was created from a prospect contact role
{% enddocs %}

{% docs int_salesforce_opportunities__has_approved_quote %}
True if the quote connected to the opportunity has been approved
{% enddocs %}

{% docs int_salesforce_opportunities__has_auto_approved_quote %}
True if the quote was automatically approved (approval time < 60 seconds)
{% enddocs %}

{% docs int_salesforce_opportunities__has_valid_prepaid_billing_client_contract %}
True if there is an active contract on the opportunity
{% enddocs %}

{% docs int_salesforce_opportunities__has_prepaid_billing_client_contract %}
True if there is a prepaid billing client contract on the opportunity
{% enddocs %}

{% docs int_salesforce_opportunities__is_prepaid_billing_client_contract_paid %}
True if there is a first payment date for the prepaid billing client contract
{% enddocs %}

{% docs int_salesforce_opportunities__is_won_order_form %}
True if the order form is won. Deal Type must be `Commmitted`, and at least one of the following must be true:
(a) the deal room status is won or has a prepaid billing client contract created
(b) a renewal opportunity referenced this opportunity as its renewed_opportunity_id, and is won or has a prepaid billing client contract created
{% enddocs %}

{% docs int_salesforce_opportunities__is_renewed_order_form %}
True if a renewal opportunity was won, and this opportunity is the renewed_opportunity_id.
{% enddocs %}

{% docs int_salesforce_opportunities__is_valid_order_form_today %}
Order form is unsynced (meaning no contract in admin), or is synced with at least 1 valid contract
{% enddocs %}

{% docs int_salesforce_opportunities__opportunity_lost_date %}
The date an opportunity was Closed Lost
{% enddocs %}

{% docs int_salesforce_opportunities__opportunity_decided_date %}
The date an opportunity was either won or lost
{% enddocs %}

{% docs int_salesforce_opportunities__first_invoice_date %}
First invoice date from the opportunity line items
{% enddocs %}

{% docs int_salesforce_opportunities__first_prepaid_billing_client_contract_created_date %}
First created date for a contract on the opportunity
{% enddocs %}

{% docs int_salesforce_opportunities__first_prepaid_billing_client_contract_payment_date %}
First payment date for a contract on the opportunity
{% enddocs %}

{% docs int_salesforce_opportunities__first_prepaid_billing_client_contract_created_date_local %}
First created date at the org local time zone for a contract on the opportunity
{% enddocs %}

{% docs int_salesforce_opportunities__first_prepaid_billing_client_contract_payment_date_local %}
First payment date at the org local time zone for a contract on the opportunity
{% enddocs %}

{% docs int_salesforce_opportunities__is_won %}
True if the opportunity was won (has opportunity_won_date)
{% enddocs %}

{% docs int_salesforce_opportunities__is_superseded_order_form %}
True if the order form was superseded
{% enddocs %}

{% docs int_salesforce_opportunities__is_active_order_form %}
`is_valid_order_form_today` is true, and current_date is between the order form start and end date
{% enddocs %}

{% docs int_salesforce_opportunities__is_active_or_signed_order_form %}
`is_valid_order_form_today` is true, and current_date is between the earlier date of signature date or start date and end date
{% enddocs %}

{% docs int_salesforce_opportunities__renewed_opportunity_id %}
If this opportunity is_renewal, then it is the related_associated_opportunity_id.
{% enddocs %}