# ResourceIQ 360

### Salesforce-Based Intelligent Consultant Allocation, Skill Matching, Workforce Utilization & Project Management System

![Salesforce](https://img.shields.io/badge/Salesforce-Platform-00A1E0)
![Apex](https://img.shields.io/badge/Apex-Development-blue)
![LWC](https://img.shields.io/badge/Lightning-Web%20Components-orange)
![Automation](https://img.shields.io/badge/Salesforce-Flow-green)
![Analytics](https://img.shields.io/badge/Reports-Dashboards-purple)

## 1. Project Overview

ResourceIQ 360 is a Salesforce-based workforce intelligence and resource management solution designed for Pinnacle Advisory Partners, a fictional professional services and consulting organization.

The platform centralizes consultant profiles, skills, project requirements, resource allocation, approval workflows, workforce utilization and management analytics.

It combines declarative Salesforce capabilities with Apex and Lightning Web Components to support intelligent, data-driven resource allocation.

## 2. Business Problem

Traditional resource management processes rely heavily on spreadsheets, manual communication and disconnected systems.

Key challenges include:

- Inefficient consultant selection and allocation.
- Difficulty identifying suitable skills and experience.
- Resource over-allocation and scheduling conflicts.
- Limited visibility into workforce availability.
- Manual approval processes.
- Inadequate project cost and utilization reporting.

## 3. Proposed Solution

ResourceIQ 360 provides:

- Centralized consultant and skill management.
- Intelligent consultant recommendations.
- Automated resource allocation validation.
- Multi-level allocation approval workflows.
- Workforce capacity and utilization monitoring.
- Role-based security and access management.
- Interactive reports and management dashboards.

## 4. Technology Stack

| Technology | Purpose |
|---|---|
| Salesforce Platform | Application development |
| Apex | Business logic and automation |
| SOQL | Database queries |
| Lightning Web Components | Interactive user interface |
| Salesforce Flow | Declarative automation |
| Custom Metadata | Configurable scoring rules |
| Approval Processes | Allocation governance |
| Salesforce Reports | Business analytics |
| Lightning Dashboards | Workforce visualization |
| Salesforce CLI | Metadata management |
| Visual Studio Code | Development environment |
| Git and GitHub | Source code version control |

## 5. System Architecture

```mermaid
flowchart TD
    A[Business Users] --> B[ResourceIQ 360 Lightning App]
    B --> C[Lightning Web Components]
    B --> D[Salesforce Flows]
    C --> E[Apex Matching Engine]
    D --> F[Approval Processes]
    E --> G[Salesforce Data Model]
    F --> G
    G --> H[Apex Triggers and Services]
    H --> I[Workforce Utilization]
    G --> J[Reports and Dashboards]
    K[Custom Metadata] --> E
```

## 6. Salesforce Data Model

### Custom Objects

| Object | API Name | Purpose |
|---|---|---|
| Consultant | Consultant__c | Consultant profiles and availability |
| Skill | Skill__c | Centralized skill catalogue |
| Consultant Skill | Consultant_Skill__c | Consultant skills and proficiency |
| Project | Projectt__c | Project information and requirements |
| Resource Allocation | Resource_Allocation__c | Consultant assignments |
| Skill Requirement | Skill_Requirementt__c | Project-specific skill requirements |

### Standard Objects

- Account
- Contact
- User

### Entity Relationship Diagram

```mermaid
erDiagram
    CONSULTANT ||--o{ CONSULTANT_SKILL : possesses
    SKILL ||--o{ CONSULTANT_SKILL : defines
    CONSULTANT ||--o{ RESOURCE_ALLOCATION : receives
    PROJECT ||--o{ RESOURCE_ALLOCATION : contains
    PROJECT ||--o{ SKILL_REQUIREMENT : requires
    SKILL ||--o{ SKILL_REQUIREMENT : specifies
    ACCOUNT o|--o{ PROJECT : associated_with
    CONTACT o|--o{ PROJECT : associated_with
    USER o|--o{ PROJECT : manages
```

The Consultant Skill object acts as a junction object using two master-detail relationships. Other business relationships are implemented using lookup relationships.

## 7. Intelligent Consultant Matching

The recommendation engine evaluates consultants using a configurable weighted scoring model.

| Evaluation Factor | Weight |
|---|---:|
| Skill Compatibility | 50% |
| Experience | 20% |
| Workforce Availability | 30% |

### Matching Formula

Match Score = (Skill Score × 0.50)
            + (Experience Score × 0.20)
            + (Availability Score × 0.30)

The engine also evaluates:

- Mandatory project skills.
- Verified skill records.
- Required proficiency levels.
- Minimum experience.
- Certification requirements and expiry.
- Consultant employment status.
- Current workforce utilization.

Eligible consultants are prioritized and ranked according to their matching scores.

The scoring weights are configurable through Salesforce Custom Metadata.

This is a rule-based intelligent recommendation system rather than a trained machine learning model.

## 8. Key Functional Modules

### Consultant Management

- Consultant profiles and employment status.
- Department and regional classification.
- Experience and hourly rate management.
- Available capacity calculation.

### Skill Management

- Centralized skill catalogue.
- Dependent picklists.
- Consultant proficiency tracking.
- Certification and skill verification.

### Project Management

- Client and internal project record types.
- Project lifecycle management.
- Project budgets and priorities.
- Dynamic Forms and Salesforce Path.
- Project-specific skill requirements.

### Resource Allocation

- Consultant and project assignment.
- Allocation percentage validation.
- Overlapping allocation capacity checks.
- Automated estimated hours and cost calculations.
- Allocation lifecycle tracking.

### Intelligent Matcher

- Interactive Lightning Web Component.
- Ranked consultant recommendations.
- Eligibility indicators.
- Skill, experience and availability scores.
- Search and filtering.
- Parent-child component communication.
- Recommendation refresh functionality.

## 9. Security and Access Management

ResourceIQ 360 implements a multi-tier security design using:

- Custom Salesforce profiles.
- Permission sets and permission set groups.
- Object-level and field-level security.
- Organization-wide defaults.
- Role hierarchy.
- Public groups.
- Criteria-based and owner-based sharing.
- Apex-managed sharing.
- Custom validation bypass permission.

### Business Personas

| Persona | Responsibility |
|---|---|
| Resource Coordinator | Consultant and allocation management |
| Project Manager | Project management and allocation approvals |
| Regional Delivery Manager | Regional oversight and approvals |
| Skills Specialist | Skill and certification management |
| Compliance Reviewer | Read-only compliance review |
| Executive Director | Strategic oversight and executive approvals |
| System Administrator | Platform administration |

Developer Edition licensing constraints require certain management personas to be simulated using available test accounts.

## 10. Declarative Automation

The application includes:

- Validation rules.
- Before-save record-triggered flows.
- After-save record-triggered flows.
- Guided allocation screen flow.
- Scheduled allocation completion flow.
- Multi-level approval process.
- Custom notification configuration.

### Approval Design

| Allocation Percentage | Approval Requirement |
|---|---|
| Up to 50% | Project Manager |
| Above 50% to 80% | Project Manager and Regional Manager |
| Above 80% | Project Manager, Regional Manager and Executive Director |

Regional and executive approvals are simulated using available Developer Edition accounts.

## 11. Apex and Platform Logic

Key Apex components include:

| Component | Responsibility |
|---|---|
| RIQMatchingEngine | Consultant scoring and recommendations |
| RIQAllocationService | Capacity validation and utilization calculation |
| RIQAllocationSharingHandler | Apex-managed allocation sharing |
| RIQAllocationTrigger | Allocation lifecycle processing |
| RIQProjectTrigger | Project-related sharing updates |
| RIQUtilizationBatch | Scheduled utilization recalculation |
| RIQMatchingAction | Invocable consultant matching |
| RIQTestDataFactory | Reusable test data |
| RIQPlatformTest | Automated Apex testing |

The implementation uses collections, aggregate queries, asynchronous processing, encapsulation and configurable business rules.

## 12. Lightning Web Components

### resourceIQMatcher

The main consultant recommendation interface.

### resourceIQMatchSummary

A reusable child component that displays recommendation statistics and supports refresh actions.

### MVC Architecture

```mermaid
flowchart LR
    A[View: LWC HTML and CSS] --> B[Controller: JavaScript]
    B --> C[Apex Controller]
    C --> D[Model: Salesforce Objects]
    D --> C
    C --> B
    B --> A
```

## 13. Reporting and Analytics

### Reports

- Consultant Utilization
- Consultant Availability
- Project Status Overview
- Allocation Approval Analysis
- Project Allocation Costs
- Consultant Skill Distribution
- Consultants Without Allocations
- Project and Workforce Analysis

### Advanced Reporting Features

- Custom report types.
- Summary reports.
- Matrix reports.
- Joined reports.
- Bucket fields.
- Cross filters.
- Summary formulas.
- Report subscriptions.
- Role-based folder sharing.

### Workforce Intelligence Dashboard

The ResourceIQ 360 dashboard includes seven components:

1. Workforce Utilization
2. Available Workforce Capacity
3. Project Status
4. Allocation Approval Status
5. Estimated Project Costs
6. Workforce Skill Distribution
7. Overall Workforce Utilization Gauge

The dashboard supports consultant filtering and configurable performance thresholds.

## 14. Demonstration Results

The sample implementation demonstrated:

- 10 consultants evaluated by the intelligent matching engine.
- Two eligible consultants achieving a 100% match for a configured sample project.
- 32 consultant-skill records displayed in the skill distribution report.
- Three consultants identified without allocation records.
- Five projects displayed in the project status report.
- Seven workforce intelligence dashboard components.

All business records are fictional demonstration data.

## 15. Repository Structure

```text
ResourceIQ-360/
├── force-app/
│   └── main/
│       └── default/
│           ├── applications/
│           ├── approvalProcesses/
│           ├── classes/
│           ├── customMetadata/
│           ├── customPermissions/
│           ├── flows/
│           ├── groups/
│           ├── layouts/
│           ├── lwc/
│           ├── objects/
│           ├── permissionSets/
│           ├── reportTypes/
│           ├── roles/
│           ├── sharingRules/
│           ├── tabs/
│           └── triggers/
├── .gitignore
├── .forceignore
├── package.json
├── sfdx-project.json
└── README.md
```

Additional metadata directories may be included in the repository.

## 16. Installation and Deployment

### Prerequisites

- Salesforce Developer Edition organization.
- Salesforce CLI.
- Visual Studio Code.
- Salesforce Extension Pack.
- Git.

### Clone Repository

```bash
git clone https://github.com/Jahnavvvii/ResourceIQ-360.git
cd ResourceIQ-360
```

### Authenticate Salesforce Organization

```bash
sf org login web --alias ResourceIQ --set-default
```

### Validate Deployment

```bash
sf project deploy start --source-dir force-app --dry-run --target-org ResourceIQ --wait 30
```

### Deploy Metadata

After successful validation:

```bash
sf project deploy start --source-dir force-app --target-org ResourceIQ --wait 30
```

### Post-Deployment Configuration

- Create and assign appropriate test users.
- Configure user roles and permission assignments.
- Configure approval hierarchy.
- Review organization-specific metadata references.
- Configure report and dashboard folder access.
- Load fictional sample data.
- Schedule workforce utilization processing.

A clean deployment to a second organization has not yet been independently verified. Some metadata may require additional dependencies or environment-specific configuration.

## 17. Testing

Run the project Apex tests using:

```bash
sf apex run test --class-names RIQPlatformTest --code-coverage --result-format human --wait 20 --target-org ResourceIQ
```

Test scenarios include:

- Consultant matching score calculation.
- Mandatory skill eligibility.
- Allocation capacity validation.
- Utilization recalculation.
- Allocation record lifecycle.
- Batch processing.
- Invocable matching functionality.

Final code coverage percentages should be recorded from the actual Salesforce test execution.

## 18. Known Limitations and Future Enhancements

- Developer Edition licensing limits the number of independent business personas.
- Matching uses current utilization rather than complete future-date capacity forecasting.
- The project status report may require a project-only report type to prevent duplicate counts as allocation records increase.
- Regional dashboard filtering depends on compatible report fields.
- Historical utilization trend reporting remains an enhancement.
- Full multi-user security testing and clean-org deployment verification remain pending.
- Future enhancements may include predictive resource planning, advanced integrations and AI-assisted recommendations.

## 19. Project Documentation

- [GitHub Repository](https://github.com/Jahnavvvii/ResourceIQ-360)
- [Implementation Documentation](https://docs.google.com/document/d/1bVfqc934Us2jCtvw1zWtyrHW3wYnlakI8pDbBevjS9s/edit?usp=sharing)
- [Project Demo Folder](https://drive.google.com/drive/folders/1SDwdib1gtpTXYTWm6pqpGscFN2TWKGuk?usp=sharing)

The demonstration video will be added to the project demo folder upon completion.

## 20. Developer Information

**Developer:** Pasupula Jahnavi

**Education:** B.Tech – Computer Science and Business Systems

**Institution:** Vignana Bharathi Institute of Technology, Hyderabad

**Certification:** Salesforce Certified Platform Developer I

- [GitHub Profile](https://github.com/Jahnavvvii)
- [Salesforce Trailblazer Profile](https://www.salesforce.com/trailblazer/dyjyzvcoc58m0ilgdf)

---

Developed as a Salesforce capstone project demonstrating application development, intelligent resource management, business process automation, platform security and workforce analytics.

**ResourceIQ 360 — Right Talent. Right Project. Right Time.**
