<html>

<head>
    <title>PEO Contracts - User Guide</title>
</head>

<body>

<h1><a href="https://deel.cloud.looker.com/explore/peo/peo_contracts" target="_blank"><img src="http://www.google.com/s2/favicons?domain=www.looker.com" height="16" width="16">PEO contracts</a> - User Guide</h1>

<nav>
    <ul>
        <li><a href="#introduction">1 - Introduction</a></li>
        <li><a href="#tables-views">2 - Tables & Views</a></li>
        <li><a href="#faqs">3 - Frequently Asked Questions (FAQs)</a></li>
        <li><a href="#glossary">4 - Glossary</a></li>
        <li><a href="#references">5 - References</a></li>
        <li><a href="#contact-information">6 - Contact Information</a></li>
        <li><a href="#feedback">7 - Feedback and Improvement</a></li>
    </ul>
</nav>

<h2 id="introduction">1 - Introduction:</h2>
<p><u><strong>Description:</strong></u> The PEO Contracts model is the authoritative source for all data related to PEO contracts. It serves as the central repository for PEO contract information.</p>
<p><u><strong>Use Case:</strong></u> This model is designed to help you monitor PEO contracts in various states and track the progress of PEO onboarding. You can use it to gain insights into the current state of PEO contracts and PEO employees.</p>
<p><u><strong>Project Slack Channel:</strong></u> <a href="https://letsdeel.slack.com/archives/C05V8VCPEHX" target="_blank"><img src="https://upload.wikimedia.org/wikipedia/commons/d/d5/Slack_icon_2019.svg" height="16" width="16">PEO Slack channel</a></p>
<p><u><strong>Business Owner:</strong></u> <a href="https://letsdeel.slack.com/team/U035CDX13ND" target="_blank"><img src="https://upload.wikimedia.org/wikipedia/commons/d/d5/Slack_icon_2019.svg" height="16" width="16">Kawtar Lahlou</a>
    <a href="https://letsdeel.slack.com/team/U033V2AHQ4D" target="_blank"><img src="https://upload.wikimedia.org/wikipedia/commons/d/d5/Slack_icon_2019.svg" height="16" width="16">Ling Lin</a>
    <a href="https://letsdeel.slack.com/team/U017016Q9LL" target="_blank"><img src="https://upload.wikimedia.org/wikipedia/commons/d/d5/Slack_icon_2019.svg" height="16" width="16">Chloe Bouaziz</a></p>
<p><u><strong>Data Owner:</strong></u> <a href="https://letsdeel.slack.com/team/U02GBLE1P1Q" target="_blank"><img src="https://upload.wikimedia.org/wikipedia/commons/d/d5/Slack_icon_2019.svg" height="16" width="16">Maciej Szturo</a></p>


<h2 id="tables-views">2 - Tables & Views:</h2>
<p><h4><u><strong>Main Table:</strong></u> PEO contracts</h4>
<p><strong>Contract details:</strong> General details about PEO contract. Most of them are coming from PrismHR.</p>
<p><strong>Employee details:</strong> General details about PEO employee. Most of them are coming from PrismHR.</p>
<p><strong>Organization details:</strong> General details about organization. Data comes from dim_organization table.</p>
<p><strong>I9 details:</strong> Details about I9 documents - section 1 and section 2.</p>
<p><strong>IDs:</strong> IDs that allow to join other tables.</p>
<p><strong>Flags:</strong> Flags (Yes/No) - indicates certain features of the contract and current state of events. Important for PEO onboarding.</p>

<p><h4><u><strong>Joined Table:</strong></u> Organization</h4>
<p>Contains all details about the organization. Joined to PEO contracts on organization_id.</p>

<p><h4><u><strong>Joined Table:</strong></u> Contract</h4>
<p>Contains all details about the contract from Deel Admin. Joined to PEO contracts on contract_id.</p>

<p><h4><u><strong>Joined Table:</strong></u> Emails</h4>
<p>Contains all details about the email communication with employee. Joined to PEO contracts on employee_email.</p>

<p><h4><u><strong>Relevant Metrics / Dimensions:</strong></u></h4>
<p><strong>PRISM_CONTRACT_STATUS:</strong>
  <ul>
        <li>STARTED = Initial state for onboarding contracts, before integrating with Prism.</li>
        <li>IN_PROGRESS =  Currently not being used.</li>
        <li>ACTIVE = Means that this contract was already created on Prism by the peo service integration.</li>
  </ul>

<p><strong>IS_EMPLOYEE_INVITED_TO_DEEL:</strong>
Flag indicating if invitation email was sent to employee (email template: PEO_EMPLOYEE_SIGNUP_INVITATION).

<p><strong>IS_EMPLOYEE_PROFILE_CREATED:</strong>
Flag indicating if employee profile exists in profiles public table. It means that profile was successfully created.

<p><strong>HAS_ADDITIONAL_DETAILS_SUBMITTED:</strong>
Flag (T/F) if onboarding step (additional details submitted) is completed. Data comes from employee_onboarding_steps table.

<p><strong>HAS_BANK_DETAILS_SUBMITTED:</strong>
Flag (T/F) if onboarding step (bank details submitted) is completed. Data comes from employee_onboarding_steps table.

<p><strong>HAS_W4_SUBMITTED:</strong>
Flag (T/F) if W-4 compliance document was provided. Data comes from tables contract_requirements and peo_file_submissions.

<p><strong>COMPLIANCE_DOCUMENTS_SUBMITTED_VS_REQUIRED:</strong>
Number of mandatory compliance docs provided vs mandatory docs required. Please have in mind that this dimension is related only to Compliance Documents section - does not contain I9 and PEO documents.

<p><strong>HAS_COMPLIANCE_DOCUMENTS_SUBMITTED:</strong>
Flag (T/F) if all mandatory compliance documents were provided. Data comes from tables contract_requirements and peo_file_submissions. Please have in mind that this flag is related only to Compliance Documents section - does not contain I9 and PEO documents.

<p><strong>HAS_I9_SECTION1_SUBMITTED:</strong>
Flag (T/F) if i9 section 1 is submitted

<p><strong>HAS_I9_SECTION2_REVIEWED_BY_REPRESENTATIVE:</strong>
Flag (T/F) if i9 section 2 is submitted and reviewed by representative

<p><strong>HAS_WSE_NOTICE_OF_PEO_RELATIONSHIP:</strong>
Flag (T/F) if WSE notice was submitted.

<p><strong>HAS_ARBITRATION_AGREEMENT_COMPLETED:</strong>
Flag (T/F) if one of PEO documents - arbitration agreement is completed. Data comes from table peo_agreements.

<p><strong>HAS_EMPLOYEE_COMMUNICATION_CONSENT_COMPLETED:</strong>
"Flag (T/F) if one of PEO documents - communication consent is completed. Data comes from table peo_agreements.



<h2 id="faqs">3 - Frequently Asked Questions (FAQs):</h2>
<p><strong>- What is PRISM_CONTRACT_STATUS and what does each status mean?:</strong>
    <ul>
        <li>STARTED = Initial state for onboarding contracts, before integrating with Prism.</li>
        <li>IN_PROGRESS =  Currently not being used.</li>
        <li>ACTIVE = Means that this contract was already created on Prism by the peo service integration.</li>
    </ul>
</p>

<h2 id="glossary">4 - Glossary:</h2>
<p> - Nothing yet</p>
<p><a href="https://deel.cloud.looker.com/extensions/marketplace_extension_data_dictionary::data-dictionary/models/product/explores/peo_contracts" target="_blank"><img src="http://www.google.com/s2/favicons?domain=www.looker.com" height="16" width="16">Data Dictionary</a> - Only for Users with Explore Access</p>

<h2 id="references">5 - References:</h2>
<p><a href="https://deel.cloud.looker.com/extensions/marketplace_extension_lookml_diagram::lookml-diagram/" target="_blank"><img src="http://www.google.com/s2/favicons?domain=www.looker.com" height="16" width="16">Looker Diagram</a> - Only for Users with Explore Access</p>
<p><a href="https://dbt-docs.deel.tools/index.html#!/overview" target="_blank"><img src="https://avatars.githubusercontent.com/u/77229014?v=4" height="16" width="16">dbt Docs</a></p>

<h2 id="contact-information">6 - Contact Information:</h2>
<p><a href="https://letsdeel.atlassian.net/servicedesk/customer/portal/41" target="_blank"><img src="http://www.google.com/s2/favicons?domain=www.atlassian.com" height="16" width="16">Data Team Service Desk</a></p>
<p><a href="https://letsdeel.slack.com/archives/CMESHSQLV" target="_blank"><img src="https://upload.wikimedia.org/wikipedia/commons/d/d5/Slack_icon_2019.svg" height="16" width="16">#deel-data</a></p>

<h2 id="feedback">7 - Feedback and Improvement:</h2>
<p>We highly value your input and experience as users of our explore. Your feedback on the clarity and usefulness of this document is essential to us. By sharing your thoughts, you play a vital role in shaping the quality of our resources.</p>
<p><a href="https://letsdeel.slack.com/archives/C05V8VCPEHX" target="_blank"><img src="https://upload.wikimedia.org/wikipedia/commons/d/d5/Slack_icon_2019.svg" height="16" width="16">#peo_data</a></p>

</body>

</html>
