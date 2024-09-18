---

navigation:
  - title: Golden Deel
  - section: 1 - Introduction
  - section: 2 - Tables & Views
  - section: 3 - FAQs
  - section: 4 - Glossary
  - section: 5 - References
  - section: 6 - Contact Information
  - section: 7 - Feedback

---

<html>

<h1> <i><a href="https://deel.cloud.looker.com/explore/product/golden_deel" target="_blank"><img src="http://www.google.com/s2/favicons?domain=www.looker.com" height=16 width=16>Golden Deel</a></i> - User Guide </h1>
<body>

<nav>
    <ul>
        <li><a href="#introduction">1 - Introduction</a></li>
        <li><a href="#explore-tables">2 - Tables & Views</a></li>
        <li><a href="#faqs">3 - Frequently Asked Questions (FAQs)</a></li>
        <li><a href="#glossary">4 - Glossary</a></li>
        <li><a href="#references">5 - References</a></li>
        <li><a href="#contact">6 - Contact Information</a></li>
        <li><a href="#feedback">7 - Feedback and Improvement</a></li>
    </ul>
</nav>



<h2 id="introduction">1 - Introduction:</h2>
<br><u><strong>Description:</strong></u> Model to monitor feature / integrations / product adoption across multiple contract types on organization level.
<br><u><strong>Use Case:</strong></u> Tracking feature / integrations / product adoption and applying scoring system for CSM team.
<br><u><strong>Project Slack Channel:</strong></u> <a href="https://letsdeel.slack.com/archives/C05QY4Y3P3L" target="_blank"><img src="https://upload.wikimedia.org/wikipedia/commons/d/d5/Slack_icon_2019.svg" height=16 width=16>Golden Deel Slack channel</a>
<br><u><strong>Business Owner:</strong></u> <a href="https://letsdeel.slack.com/team/U056LKZP1BN" target="_blank"><img src="https://upload.wikimedia.org/wikipedia/commons/d/d5/Slack_icon_2019.svg" height=16 width=16>Markiyan Matsekh</a>
<a href="https://letsdeel.slack.com/team/U044R301STC" target="_blank"><img src="https://upload.wikimedia.org/wikipedia/commons/d/d5/Slack_icon_2019.svg" height=16 width=16>Tal Tuchman</a>
<br><u><strong>Data Owner:</strong></u> <a href="https://letsdeel.slack.com/team/U05LV737LSV" target="_blank"><img src="https://upload.wikimedia.org/wikipedia/commons/d/d5/Slack_icon_2019.svg" height=16 width=16>Luiza Milene</a>
<a href="https://letsdeel.slack.com/team/U02GBLE1P1Q" target="_blank"><img src="https://upload.wikimedia.org/wikipedia/commons/d/d5/Slack_icon_2019.svg" height=16 width=16>Maciej Szturo</a>

<h2 id="explore-tables">2 - Tables & Views:</h2>
<p><H3><u><strong>Main Table:</strong></u> Golden Deel</H3>
<p><H4><u><strong>FEATURES</strong></u></H4>

<br><br><strong>Key:</strong>
  <li>No adoption: Your client is not using the feature at all</li>
  <li>Early Adoption: No points, but your client is close!</li>
  <li>Adopted: Points!</li>

<br><br><strong>Autopay:</strong>
<br>Explanation: Tracks automated invoice payments per contract. Measures the percentage of active contracts with at least one invoice paid with automation out of all active contracts.
<br>Relevant contract types: IC (Independent Contractor) and EOR
<br>Thresholds:
  <li>no_adoption: 0%</li>
  <li>early_adoption: Less than 30% of contracts</li>
  <li>adopted: 30% or more contracts</li>

<br><br><strong>Background Checks:</strong>
<br>Explanation: Tracks background checks per contract. Measures the number of active contracts of the relevant type with at least one background check performed in the last 6 months.
<br>Relevant contract types: IC & EOR contracts
<br>Thresholds:
  <li>adopted: at least one background check performed in the last 6 months</li>
  <li>no_adoption: no background checks performed</li>

<br><br><strong>Benefits:</strong>
<br>Explanation: Tracks EOR contract enrollment to benefits.
<br>Relevant contract types: EOR
<br>Thresholds:
  <li>no_adoption: 0 contracts enrolled</li>
  <li>early_adoption: When there are 5 more more active EOR contracts - Less than 3 contracts enrolled</li>
  <li>adopted: When there are 5 more more active EOR contracts - 3 or more contracts enrolled</li>
  <li>adopted: When there are less than 5 active EOR contracts - 1 or more contracts enrolled</li>

<br><br><strong>Custom Fields:</strong>
<br>Explanation: Tracks usage of Custom fields to store employee information. Measures the percentage of workers who have a custom field value applied to them.
<br>Relevant contract types: All (Deel HR needs to be activated)
<br>Thresholds:
  <li>no_adoption: 0%</li>
  <li>early_adoption: less than 10% of contracts</li>
  <li>adopted: 10% of contracts or more</li>

<br><br><strong>Documents:</strong>
<br>Explanation: Tracks document engagement per contract. Measures the percentage of active workers who engaged with at least 1 document type (sign, acknowledge, upload) in the last 180 days.
<br>Relevant contract types: All (Deel HR needs to be activated)
<br>Thresholds:
  <li>no_adoption: 0%</li>
  <li>early_adoption: Less than 2% of contracts</li>
  <li>adopted: 2% or more contracts</li>

<br><br><strong>Deel HR:</strong>
<br>Explanation: Tracks setup moment of Deel HR. Consider an organization having a setup of Deel HR when Deel HR is enabled and:
  <li>SMB: More than 80% workers added to Deel HR</li>
  <li>MM/ENT: 100% workers added to Deel HR</li>
<br>Relevant contract types: All
<br>Thresholds:
  <li>no_setup: SMB: less than 80% workers added to Deel HR  |  MM/ENT: less than 100% workers added to Deel HR</li>
  <li>setup: SMB: More than 80% workers added to Deel HR  |  MM/ENT: 100% workers added to Deel HR</li>

<br><br><strong>Deel AI:</strong>
<br>Explanation: Tracks adoption of Deel AI. Consider an organization adopted when there were at least 5 conversations in the last 30 days or 15 conversations in the last 90 days.
<br>Relevant contract types: All
<br>Thresholds:
  <li>no_adoption: No conversations in the last 90 days</li>
  <li>early_adoption: At least 1 conversation in the last 90 days</li>
  <li>adopted: At least 5 conversations in the last 30 days or 15 conversations in the last 90 days</li>

<br><strong>Equipment:</strong>
<br>Explanation: Tracks equipment usage per contract. Measures the percentage of active contracts with at least one equipment currently tracked out of all relevant contracts. This includes HOFY or equipment tracked through Deel.
<br>Relevant contract types: All
<br>Thresholds:
  <li>no_adoption: 0%</li>
  <li>early_adoption:  Less than 10% of contracts</li>
  <li>adopted: 10% or more contracts</li>

<br><br><strong>Equity:</strong>
<br>Explanation: Tracks equity tracking per contract. Measures the percentage of workers with Equity grant tracked on Deel (both synced through an external equity system and manually added) or when equity service was enabled for client.
<br>Relevant contract types: All (To start using Deel Equity management for EOR contracts, a call with the equity services team is required)
<br>Thresholds:
  <li>no_adoption: 0%</li>
  <li>early_adoption: less than 5% of contracts with equity</li>
  <li>adopted: Equity service enabled or 5% or more contracts with equity</li>

<br><br><strong>Expenses:</strong>
<br>Explanation: Tracks expense submissions per contract. Measures the percentage of active workers who submitted an expense in the last 3 months.
<br>Relevant contract types: EOR
<br>Thresholds:
  <li>no_adoption: 0%</li>
  <li>early_adoption: Less than 30% of contracts</li>
  <li>adopted: 30% or more contracts</li>

<br><br><strong>Misclassification Assessment:</strong>
<br>Explanation: Tracks workers who've had an assessment done for in the last 12 months.
<br>Relevant contract types: IC (Independent Contractor), all types except Shield.
<br>Thresholds:
  <li>no_adoption: 0%</li>
  <li>early_adoption: less than 10% of workers</li>
  <li>adopted: 10% of workers or more</li>

<br><br><strong>Org Chart:</strong>
<br>Explanation: Tracks organizational structure. Measures the percentage of workers with a direct manager assigned.
<br>Relevant contract types: All (Deel HR needs to be activated)
<br>Thresholds:
  <li>no_adoption: Less than 85%</li>
  <li>adopted: 85% or more workers with a direct manager assigned</li>

<br><br><strong>Roles:</strong>
<br>Explanation: Feature tracked on organization level. An organization is considered to have adopted Roles when they have at least 2 profiles with non-admin role (any other role than org or group admin). If one profile has multiple roles assigned, we just consider the one with the highest permissions.
<br>Relevant contract types: All
<br>Thresholds:
  <li>adopted: minimum 2 other roles</li>
  <li>no_adoption: all other setups</li>

<br><br><strong>Time Off:</strong>
<br>Explanation: Tracks Time-off requests submitted on Deel HR. Measures the total number of time off requests submitted out of total active workers on Deel HR.
<br>Relevant contract types: All except IC
<br>Thresholds:
  <li>no_adoption: 0%</li>
  <li>early_adoption: less than 20% of contracts</li>
  <li>adopted: 20% of contracts or more</li>

<br><br><strong>Travel Insurance:</strong>
<br>Explanation: Tracks active travel insurance per contract. Measures the percentage of active workers with travel insurance.
<br>Relevant contract types: EOR / IC shield
<br>Thresholds:
  <li>no_adoption: 0%</li>
  <li>early_adoption: less than 5% of contracts</li>
  <li>adopted: 5% of contracts or more</li>

<br><br><strong>Workflows:</strong>
<br>Explanation: Tracks organizational workflows. Measures the number of organizations with at least one workflow.
<br>Relevant contract types: All (Deel HR needs to be activated)
<br>Thresholds:
  <li>no_adoption: 0 workflows</li>
  <li>early_adoption: less than 2 workflows</li>
  <li>adopted: 2 workflows or more</li>

<p><H4><u><strong>ENGAGEMENT</strong></u></H4>

<br><br><strong>Key:</strong>
  <li>No adoption: No engagement at all</li>
  <li>Early Adoption: No points, but your client is close!</li>
  <li>Adopted: Points!</li>

<br><br><strong>Referrals made:</strong>
<br>Explanation: Tracks referrals made by clients in the last 6 months.
<br>Thresholds:
  <li>no_adoption: 0 referrals made</li>
  <li>adopted: at least 1 referral made</li>

<br><br><strong>Referrals closed:</strong>
<br>Explanation: Tracks referrals made by clients and successfully closed in the last 6 months.
<br>Thresholds:
  <li>no_adoption: 0 referrals made and closed</li>
  <li>adopted: at least 1 referral made and closed</li>


<p><H4><u><strong>CONTRACTS</strong></u></H4>
<br><br><strong>Active contracts:</strong> Currently active contracts of a given type per organisation. Definitions of active contracts are available under this link:
<a href="https://docs.google.com/document/d/1HkM1Vo3c27ekheivobUVoaseitcItxmccpxnCXoTzN4/edit?usp=sharing" target="_blank"><img src="https://upload.wikimedia.org/wikipedia/commons/thumb/6/66/Google_Docs_2020_Logo.svg/800px-Google_Docs_2020_Logo.svg.png" height=16 width=16>All Contracts activity definitions</a>
</p>

<p><H4><u><strong>INTEGRATIONS</strong></u></H4>
<br><br><strong>Active Integrations:</strong> Currently active integrations of a given type per organisation.
</p>



<p><H4><u><strong>Relevant Metrics:</strong></u></H4></p>
<p><br><u><strong>Count Organizations:</strong></u>
<br>Count unique organizations
</p>

<p><br><u><strong>Count golden organizations:</strong></u>
<br>Count of organizations marked as Golden (Organization is golden when collects at least 10 points)
</p>

<p><br><u><strong>Pct Golden organizations:</strong></u>
<br>Calculates the ratio between:
<br>A) Count of organizations marked as Golden
<br>B) Count unique organizations
</p>




<h2 id="faqs">3 - Frequently Asked Questions (FAQs):</h2>
<p>- No questions yet</p>


<h2 id="glossary">4 - Glossary:</h2>


<p> <a href="https://deel.cloud.looker.com/extensions/marketplace_extension_data_dictionary::data-dictionary/models/product/explores/golden_deel" target="_blank"><img src="http://www.google.com/s2/favicons?domain=www.looker.com" height=16 width=16>Data Dictionary</a> - Only for Users with Explore Access</p>


<h2 id="references">5 - References:</h2>
<p> <a href="https://deel.cloud.looker.com/extensions/marketplace_extension_lookml_diagram::lookml-diagram/" target="_blank"><img src="http://www.google.com/s2/favicons?domain=www.looker.com" height=16 width=16>Looker Diagram</a> - Only for Users with Explore Access </p>
<p> <a href="https://dbt-docs.deel.tools/index.html#!/overview" target="_blank"><img src="https://avatars.githubusercontent.com/u/77229014?v=4" height=16 width=16>dbt Docs</a> </p>


<h2 id="contact">6 - Contact Information:</h2>
<p> <a href="https://letsdeel.atlassian.net/servicedesk/customer/portal/41" target="_blank"><img src="http://www.google.com/s2/favicons?domain=www.atlassian.com" height=16 width=16>Data Team Service Desk</a> </p>
<a href="https://letsdeel.slack.com/archives/CMESHSQLV" target="_blank"><img src="https://upload.wikimedia.org/wikipedia/commons/d/d5/Slack_icon_2019.svg" height=16 width=16>#deel-data</a>


<h2 id="feedback">7 - Feedback and Improvement:</h2>
<p>We highly value your input and experience as users of our explore. Your feedback on the clarity and usefulness of this document is essential to us. By sharing your thoughts, you play a vital role in shaping the quality of our resources.</p>
<a href="https://letsdeel.slack.com/archives/CMESHSQLV" target="_blank"><img src="https://upload.wikimedia.org/wikipedia/commons/d/d5/Slack_icon_2019.svg" height=16 width=16>#deel-data</a>


</body>
</html>
