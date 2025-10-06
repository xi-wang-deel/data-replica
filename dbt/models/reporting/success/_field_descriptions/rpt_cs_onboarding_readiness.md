# rpt_cs_onboarding_readiness

{% docs rpt_cs_onboarding_readiness__unique_key %}
Unique key of the model, consisting of Success Plan ID & Success Plan Product.
{% enddocs %}

{% docs rpt_cs_onboarding_readiness__cor_opportunity_line_item_id %}
Opportunity Line Item ID for a COR (shield) product.
{% enddocs %}

{% docs rpt_cs_onboarding_readiness__eor_opportunity_line_item_id %}
Opportunity Line Item ID for an EOR product.
{% enddocs %}

{% docs rpt_cs_onboarding_readiness__ic_opportunity_line_item_id %}
Opportunity Line Item ID for an IC product.
{% enddocs %}

{% docs rpt_cs_onboarding_readiness__gp_opportunity_line_item_id %}
Opportunity Line Item ID for a GP product.
{% enddocs %}

{% docs rpt_cs_onboarding_readiness__peo_opportunity_line_item_id %}
Opportunity Line Item ID for a PEO product.
{% enddocs %}

{% docs rpt_cs_onboarding_readiness__usp_opportunity_line_item_id %}
Opportunity Line Item ID for a USP product.
{% enddocs %}

{% docs rpt_cs_onboarding_readiness__opportunity_line_item_id %}
Opportunity Line Item ID corresponding to the product on this record (this field will pick one of the 6 product-specific Opportunity Line Item IDs accordingly).
{% enddocs %}

{% docs rpt_cs_onboarding_readiness__opportunity_id %}
Opportunity ID for the Success Plan.
{% enddocs %}

{% docs rpt_cs_onboarding_readiness__onboarding_project_id %}
Onboarding Project ID for the Success Plan.
{% enddocs %}

{% docs rpt_cs_onboarding_readiness__missing_data_details %}
This field indicates which data points are missing in order for the record to be considered 'complete' (related to the is_data_available flag).
{% enddocs %}

{% docs rpt_cs_onboarding_readiness__employee_onboarding_step_completion_date %}
Date when the client onboarded their employee(s):
* COR / Shield: Earliest Start Date of the organization's first shielded IC contract, with a Start Date set on the same month as the OF Expected Go-Live Date for the Success Plan.
* EOR: Earliest Start Date of the organization's first EOR contract, with a Start Date set on the same month as the OF Expected Go-Live Date for the Success Plan.
* GP: Date when the client added employees.
* IC: Earliest Start Date of the organization's first non-shielded IC contract, with a Start Date set on the same month as the OF Expected Go-Live Date for the Success Plan.
* PEO: Date when the client added employees.
* USP: Date when the client added employees.
{% enddocs %}

{% docs rpt_cs_onboarding_readiness__client_ready_date %}
Date from which the client is considered ready to be onboarded:
* COR / Shield: Earliest Creation Date of the organization's first shielded IC contract, with a Start Date set on the same month as the OF Expected Go-Live Date for the Success Plan.
* EOR: Earliest Creation Date of the organization's first EOR contract, with a Start Date set on the same month as the OF Expected Go-Live Date for the Success Plan.
* GP: Date when the organization uploaded the documents required for onboarding.
* IC: Earliest Creation Date of the organization's first non-shielded IC contract, with a Start Date set on the same month as the OF Expected Go-Live Date for the Success Plan.
* PEO: Date when an OBM was assigned to the Onboarding Project.
* USP: Date when the organization uploaded the documents required for onboarding.
{% enddocs %}

{% docs rpt_cs_onboarding_readiness__client_ready_deadline_date_of_gld %}
Deadline date for the client to be ready to be onboarded, based on the OF Expected Go-Live Date - is the client is not ready by this date, the Onboarding teams should not be held accountable for any eventual onboarding delays:
* COR / Shield: 5 days prior to the OF Expected Go-Live Date.
* EOR: 5 days prior to the OF Expected Go-Live Date.
* GP: 10 days prior to the OF Expected Go-Live Date (or 40, in case of a specialized success plan - see is_specialized_gp flag).
* IC: 5 days prior to the OF Expected Go-Live Date.
* PEO: 30 days prior to the OF Expected Go-Live Date (or 30 business days in case the Success Plan also includes benefits).
* USP: 15 days prior to the OF Expected Go-Live Date.
{% enddocs %}

{% docs rpt_cs_onboarding_readiness__client_ready_deadline_date_current_gld %}
Deadline date for the client to be ready to be onboarded, based on the Current Expected Go-Live Date - is the client is not ready by this date, the Onboarding teams should not be held accountable for any eventual onboarding delays:
* COR / Shield: 5 days prior to the Current Expected Go-Live Date.
* EOR: 5 days prior to the Current Expected Go-Live Date.
* GP: 10 days prior to the Current Expected Go-Live Date (or 40, in case of a specialized success plan - see is_specialized_gp flag).
* IC: 5 days prior to the Current Expected Go-Live Date.
* PEO: 30 days prior to the Current Expected Go-Live Date (or 30 business days in case the Success Plan also includes benefits).
* USP: 15 days prior to the Current Expected Go-Live Date.
{% enddocs %}

{% docs rpt_cs_onboarding_readiness__client_ready_deadline_date_target_gld %}
Deadline date for the client to be ready to be onboarded, based on the Target Go-Live Date - is the client is not ready by this date, the Onboarding teams should not be held accountable for any eventual onboarding delays:
* COR / Shield: 5 days prior to the Target Go-Live Date.
* EOR: 5 days prior to the Target Go-Live Date.
* GP: 10 days prior to the Target Go-Live Date (or 40, in case of a specialized success plan - see is_specialized_gp flag).
* IC: 5 days prior to the Target Go-Live Date.
* PEO: 30 days prior to the Target Go-Live Date (or 30 business days in case the Success Plan also includes benefits).
* USP: 15 days prior to the Target Go-Live Date.
{% enddocs %}

{% docs rpt_cs_onboarding_readiness__is_fake_entity_id %}
Flag that determines whether or not the entity ID associated with the Success Plan is fake.
{% enddocs %}

{% docs rpt_cs_onboarding_readiness__is_specialized_gp %}
Flag that determines whether or not the GP Success Plan is specialized:
* Account Owner Segment is 'ENT' 
or
* Account Owner Segment in ('MM', 'SMB') and Sales Expected First Pay Cycle Quantity > 30
{% enddocs %}

{% docs rpt_cs_onboarding_readiness__is_data_complete %}
Flag that determines whether or not the record can be considered complete from a data availability standpoint - in order to be considered complete, the record must:
* Have an Entity ID that is not fake, if the product is GP, PEO or USP
* Have a OF Expected Go-Live Date
{% enddocs %}

{% docs rpt_cs_onboarding_readiness__is_onboarding_delayed %}
Flag that determines whether or not the onboarding is delayed for the Success Plan + Product combination, based on the comparison between Actual Go-Live Date (or lack of one) and OF Expected Go-Live Date.
{% enddocs %}

{% docs rpt_cs_onboarding_readiness__is_client_ready %}
Flag that determines whether or not the client is ready for onboarding (based on the existence or lack of a Client Ready Date).
{% enddocs %}

{% docs rpt_cs_onboarding_readiness__is_client_readiness_delay_of_gld %}
Flag that determines whether or not the client's not ready for onboarding on time, based on the OF Expected Go-Live Date (comparison between Client Ready Date and Client Ready Deadline Date Sales GLD).
{% enddocs %}

{% docs rpt_cs_onboarding_readiness__is_client_readiness_delay_current_gld %}
Flag that determines whether or not the client's not ready for onboarding on time, based on the Current Expected Go-Live Date (comparison between Client Ready Date and Client Ready Deadline Date Current GLD).
{% enddocs %}

{% docs rpt_cs_onboarding_readiness__is_client_readiness_delay_target_gld %}
Flag that determines whether or not the client's not ready for onboarding on time, based on the Target Go-Live Date (comparison between Client Ready Date and Client Ready Deadline Date Target GLD).
{% enddocs %}

{% docs rpt_cs_onboarding_readiness__is_onboarding_before_order_form %}
Flag that determines whether or not the onboarding started before an order form was created (comparison between Onboarding Date and Order Form Signed Date).
{% enddocs %}

{% docs rpt_cs_onboarding_readiness__count_cor_contracts_created_within_first_cycle %}
Count of shielded IC contracts created, with a Start Date set on the same month as the OF Expected Go-Live Date for the Success Plan or after.
{% enddocs %}

{% docs rpt_cs_onboarding_readiness__count_cor_contracts_created %}
Count of shielded IC contracts created, with a Start Date set on the same month as the OF Expected Go-Live Date for the Success Plan or after, and before the Success Plan Closed Date (if it exists).
{% enddocs %}

{% docs rpt_cs_onboarding_readiness__count_eor_contracts_created_within_first_cycle %}
Count of EOR contracts created, with a Start Date set on the same month as the OF Expected Go-Live Date for the Success Plan or after.
{% enddocs %}

{% docs rpt_cs_onboarding_readiness__count_eor_contracts_created %}
Count of EOR contracts created, with a Start Date set on the same month as the OF Expected Go-Live Date for the Success Plan or after, and before the Success Plan Closed Date (if it exists).
{% enddocs %}

{% docs rpt_cs_onboarding_readiness__count_ic_contracts_created_within_first_cycle %}
Count of non-shielded IC contracts created, with a Start Date set on the same month as the OF Expected Go-Live Date for the Success Plan or after.
{% enddocs %}

{% docs rpt_cs_onboarding_readiness__count_ic_contracts_created %}
Count of non-shielded IC contracts created, with a Start Date set on the same month as the OF Expected Go-Live Date for the Success Plan or after, and before the Success Plan Closed Date (if it exists).
{% enddocs %}

{% docs rpt_cs_onboarding_readiness__count_gp_contracts_created_within_first_cycle %}
Count of GP contracts created, with a Start Date set on the same month as the OF Expected Go-Live Date for the Success Plan or after.
{% enddocs %}

{% docs rpt_cs_onboarding_readiness__count_gp_contracts_created %}
Count of GP contracts created, with a Start Date set on the same month as the OF Expected Go-Live Date for the Success Plan or after, and before the Success Plan Closed Date (if it exists).
{% enddocs %}

{% docs rpt_cs_onboarding_readiness__count_peo_contracts_created_within_first_cycle %}
Count of PEO contracts created, with a Start Date set on the same month as the OF Expected Go-Live Date for the Success Plan or after.
{% enddocs %}

{% docs rpt_cs_onboarding_readiness__count_peo_contracts_created %}
Count of PEO contracts created, with a Start Date set on the same month as the OF Expected Go-Live Date for the Success Plan or after, and before the Success Plan Closed Date (if it exists).
{% enddocs %}

{% docs rpt_cs_onboarding_readiness__count_usp_contracts_created_within_first_cycle %}
Count of USP contracts created, with a Start Date set on the same month as the OF Expected Go-Live Date for the Success Plan or after.
{% enddocs %}

{% docs rpt_cs_onboarding_readiness__count_usp_contracts_created %}
Count of USP contracts created, with a Start Date set on the same month as the OF Expected Go-Live Date for the Success Plan or after, and before the Success Plan Closed Date (if it exists).
{% enddocs %}

{% docs rpt_cs_onboarding_readiness__count_total_contracts_created_within_first_cycle %}
Count of total COR (SHD), EOR, IC, GP, PEO and USP contracts created, with a Start Date set on the same month as the OF Expected Go-Live Date for the Success Plan or after.
{% enddocs %}

{% docs rpt_cs_onboarding_readiness__count_total_contracts_created %}
Count of COR (SHD), EOR, IC, GP, PEO and USP contracts created, with a Start Date set on the same month as the OF Expected Go-Live Date for the Success Plan or after, and before the Success Plan Closed Date (if it exists).
{% enddocs %}

{% docs rpt_cs_onboarding_readiness__onboarding_days_of_gld %}
Number of days between Onboarding Date and OF Expected Go-Live Date.
{% enddocs %}

{% docs rpt_cs_onboarding_readiness__onboarding_days_current_gld %}
Number of days between Onboarding Date and Current Expected Go-Live Date.
{% enddocs %}

{% docs rpt_cs_onboarding_readiness__onboarding_days_target_gld %}
Number of days between Onboarding Date and Target Go-Live Date.
{% enddocs %}