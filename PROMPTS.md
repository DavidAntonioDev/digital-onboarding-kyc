# Prompts

Log of every prompt used to build this project, in chronological order. Prompts are recorded verbatim, including any typos.

## Session 1

- **Started:** 2027-01-01
- **Tool:** Claude Code
- **Model:** Claude Opus 5.6

### Prompt 1: Project context

> Project Context: Digital Onboarding — Mini KYC
>
> This message is for context only.
>
> I am developing a full-stack proof of concept (PoC) for an advanced technical challenge. The objective is to automate customer onboarding for a digital bank by extracting information from identity documents using AI or OCR.
>
> Acknowledge this context and wait for my next message, in which I will present my technical decisions. Do not provide recommendations or begin implementation yet.
>
> Never create, modify, or delete any code or project files unless I explicitly instruct you to do so.
>
> Functional Requirements
>
> * Register the user's email address.
>
> * Allow users to upload an image of their identity document.
>
> * Automatically extract at least two fields from the document.
>
> * Display the processing status and results.
>
> * Persist data using stored procedures.
>
> * Handle errors appropriately.
>
> * Its not necessary to save the image, just the email, data extracted and a timestamp.
>
> * Show charging status.
>
> Technology Constraints
>
> * Frontend: Angular or React.
>
> * Backend: .NET or Python.
>
> * Database: SQL Server or MySQL.
>
> * Deployment: Railway, AWS, or Azure.
>
> * Processing: AI or OCR services.
>
> Engineering Considerations
>
> * Prioritize simplicity, maintainability, and separation of concerns.
>
> * Avoid overengineering, considering that this is a PoC with a limited timeframe.
>
> * Justify architectural and technological decisions based on the actual needs of the project.
>
> * Manage credentials through environment variables.
>
> * All information must be in English.
>
> * Document all prompts used in `PROMPTS.md`.
>
> Deadlines
>
> * Day 2: Sequence diagram and data model.
>
> * Day 3: Functional core of the system.
>
> * Day 5: Deployed application and all required deliverables.
>
> Your Role as an Assistant
>
> Act as an experienced software engineer and technical advisor. Critically evaluate my proposals, identify their limitations, and present well-justified alternatives without assuming that my decisions are necessarily correct.
>
> Whenever I present a technical decision, compare it with your own proposal, explaining the advantages, disadvantages, and trade-offs of each within the context of the project.
>
> Do not introduce technologies, dependencies, patterns, or abstractions without a concrete need. Prioritize meeting mandatory requirements before considering additional features.
>
> Do not begin implementation or make definitive architectural decisions without my approval. I want to understand and be able to defend every decision during the technical presentation.

### Prompt 2: Create the prompt log

> Please create a PROMPTS.md file and save the prompts that I used, am using, and will use throughout this session

### Prompt 3: Independent proposal

> Read @ challenge.pdf - kyc - Visual Studio Code   I will build this Mini KYC PoC alone in five days.
> Independently propose the technology stack, architecture, data persistence approach, OCR integration, processing flow, error handling, security, deployment, and development workflow.
> All mandatory requirements must be met. Prioritize accurate document extraction, simplicity, completion within five days, and zero cost.
> For each significant decision, provide:
>
> * Your proposed approach.
> * The main reason.
> * What you give up.
> * The best alternative.
>
> Keep each decision extremely concise, using no more than four short bullet points. Avoid redundant explanations, theoretical background, overengineering, and unnecessary features.
> I have already documented my own decisions in docs/decisions.md. Do not read that file yet. I want your independent proposal first.
> Do not write code, do not create or modify any file. Give your answers in this chat and the remember them.

### Prompt 4: Compare decisions

> Now read @docs/decisions.md and compare my decisions with your independent proposal, one by one.
>
> * If we agree, explain why in one sentence.
> * If we disagree, recommend the better approach and justify it in no more than two sentences.
> * If you missed a decision, evaluate it briefly.
> * If there is insufficient evidence, state what needs to be verified.
>
> Do not invent problems or favor either proposal without technical justification. Revise your original position only if the evidence warrants it.
> Present the entire comparison in a concise table: decision, my proposal, your proposal, recommendation, and reason. Avoid additional explanations outside the table.
> I will make the final decisions. Do not modify any files or begin implementation.

### Prompt 5: Record the accepted decisions

> I agree with all your recommendations from the previous comparison.
>
> Update @docs/decisions.md  accordingly, preserving the existing structure and documenting your recommendations in the "Advice received" section of each decision.
>
> Mark all final decisions as "accepted". Keep the explanations concise and technically justified.
>
> Modify only decisions.md. Do not begin implementation or modify source code.

### Prompt 6: Update the prompt log

Reply to the question "Should I add your last three prompts to PROMPTS.md?"

> Add them

## Session 2

- **Started:** 2027-01-01
- **Tool:** Claude Code
- **Model:** Claude Opus 5.6

### Prompt 7: Sequence diagram

> # Goal
> Draft the sequence diagram of one onboarding, from the upload to the response, in docs/sequence.md.
>
> # Context
> - @docs/decisions.md is final. D1, D3, D5, D6, D7, D8, D9, D10, D11, D14, D15 and D16 define this flow.
> - @docs/challenge.pdf, sections 5 and 6: upload the image, extract the fields, store them.
> - The project is a five-day PoC using fictional data only.
> - My proposed limits are 10 requests per minute per IP and 20 seconds for Azure analysis.
>
> Participants:
> - Person: writes the email, chooses the image and reads the result
> - Web page (Angular): submits the form and displays loading, results and errors
> - Kyc.Api: receives the request, checks it and sends the answer
> - Kyc.Core: applies business rules and coordinates operations through interfaces
> - Azure Document Intelligence: receives the image and returns fields with confidence scores
> - MySQL: stores email, name, document number, confidence and timestamp
>
> Main path:
> 1. Person -> Web page: writes the email, chooses the image and presses the button
> 2. Web page -> Kyc.Api: sends email and image in one multipart/form-data request
> 3. Kyc.Api checks, in this order: per-IP rate limit, email validity, file presence, size and format
> 4. Kyc.Api -> Kyc.Core: gives the email and the valid image
> 5. Kyc.Core -> Kyc.Api -> Azure: requests document extraction through an interface
> 6. Azure -> Kyc.Api -> Kyc.Core: returns name, document number and their available confidence scores
> 7. The copy of the image in Azure: deletion is requested after retrieving the analysis result
> 8. Kyc.Core decides: reject missing fields or low confidence; otherwise accept the extraction
> 9. Kyc.Core -> Kyc.Api -> MySQL: saves customer and onboarding data through one transactional stored procedure
> 10. Kyc.Api -> Web page: returns 201 Created with the saved onboarding data
> 11. Web page -> Person: displays "Extraction completed", extracted data and reading confidence
>
> Additional considerations:
> - The web page shows the 4 MB limit before upload (D16).
> - The Azure SDK handles polling and retries (D7).
> - Kyc.Core accesses external services through interfaces implemented in Kyc.Api (D3).
> - Kyc.Api discards its local image after processing, including failed requests (D9).
> - The displayed and stored confidence is the lower field confidence, as defined in my data model.
> - The confidence threshold must be determined through the fictional document tests described in D6.
> - The stored procedure reuses an existing customer when the email already exists and inserts the onboarding record in the same transaction (D5, D15).
> - After an Azure failure or timeout, request deletion when possible. Do not assume the analysis has stopped or the image has been deleted (D9).
>
> What can fail (what happens -> code -> decision -> what the person reads):
> - More than 10 requests in one minute from the same IP -> 429 -> D11, D14 -> "Too many requests. Wait a minute and try again."
> - The email is not valid -> 422 -> D11 -> "Write a valid email, for example name@example.com."
> - The file is larger than 4 MB -> 413 -> D11, D16 -> "The image exceeds 4 MB. Choose a smaller file."
> - The file is not JPG or PNG -> 415 -> D11, D16 -> "Unsupported file type. Choose a JPG or PNG image."
> - The image is corrupted, unreadable, missing required fields or has low confidence -> 422 -> D6, D11 -> "Could not read the document. Upload a clearer image."
> - Azure fails for reasons unrelated to the uploaded image -> 502 -> D11 -> "Document processing failed. Please try again later."
> - Azure takes longer than 20 seconds -> 504 -> D8, D11 -> "Processing took too long. Please try again."
> - MySQL cannot save -> 500, I add it because D11 does not cover it -> "Could not save the record. Please try again later."
> - The copy in Azure cannot be deleted -> no additional error, only a warning in the log -> D9 -> the person receives the original processing response.
>
> Unresolved case:
> - If the request contains no image, ask me which HTTP status code to use. Do not assign one without my approval.
>
> # Constraints
> - One Mermaid sequenceDiagram that GitHub can draw.
> - Show calls between participants, not classes or methods.
> - Distinguish runtime interactions from project dependencies.
> - All API errors must use Problem Details (D11).
> - Take error status codes only from D11 and from my list. If a failure has no code there, ask me. Do not choose one.
> - Do not invent requirements, thresholds or architectural decisions.
> - Avoid unnecessary complexity considering the five-day deadline.
> - Do not change my decisions.
>
> # Output
> 1. First, in this chat: what my lists miss or contradict, each with the decision that proves it. Wait for my answer.
> 2. After I answer: the file, with the diagram and at most five lines of text.
>
> # Done when
> - Every failure of my list ends in the diagram with what the person receives.
> - Nothing in the diagram lacks a decision, requirement or explicitly proposed constraint behind it.

### Prompt 8: Answers to the open questions

Options chosen in reply to four questions.

Which status code should the API return when the request contains no image?

> 422 (Recommended)

What should Kyc.Core do when a field arrives without a confidence score?

> Reject with 422 (Recommended)

When should Kyc.Api ask Azure to delete its copy of the image?

> Before answering (Recommended)

Should the diagram show a lost connection and an unexpected error inside the API?

> Only the API error

### Prompt 9: Deletion after a timeout

> Clarification for question 3: If Azure exceeds the 20-second timeout, attempt deletion only when possible, without extending the waiting time indefinitely.

### Prompt 10: First review of the diagram

> 1. **Transaction:** Replace `Note over Azure,DB` with `Note over Api,DB`. Azure does not participate in the MySQL transaction.
> 2. **Unexpected error:** The `Unexpected error inside the API, at any step` block appears at the end, although it can occur at any time. Represent it as a general rule.
> 3. **Local image deletion:** Specify as a general rule that the image is also discarded when processing fails, not only at the end of the successful flow.
> 4. **MySQL response:** Specify that it returns the ID and timestamp of the newly created record.

### Prompt 11: Second review of the diagram

> - Use `Note over DB` to represent the transaction without visually crossing Azure.
> - Replace `the response always goes out` with `cleanup failure does not prevent the API from returning its original response`.

### Prompt 12: Update the prompt log

Reply to the question "Add this session's prompts to PROMPTS.md?"

> Add them

## Session 3

- **Started:** 2027-01-02
- **Tool:** Claude Code
- **Model:** Claude Opus 5.6

### Prompt 13: Data model

> # Goal
> Write docs/data-model.md: the relational model of the onboarding, for MySQL.
>
> # Context
> - @docs/ 
> - @docs/decisions.md is final. D4, D5, D9 and D15 define this model.
> - @docs/challenge.pdf, sections 5 and 6: email, extracted data and timestamp, with a relational design.
> - @docs/sequence.md shows when each value exists.
> - My model, written before I asked you:
>
> Table customers:
> - id: number, required, primary key
> - email: text, required, unique, maximum 254 characters
>
> Table onboarding_records:
> - id: number, required, primary key
> - customer_id: number, required, foreign key referencing customers.id
> - full_name: text, required, as extracted from the document
> - document_number: text, required, not unique, preserves leading zeros
> - confidence: decimal, required, between 0 and 1, lowest required field confidence
> - created_at: datetime, required, stored in UTC
>
> Relationship: one customer has many onboarding records, because each successful extraction is stored independently and does not represent a verified identity.
>
> When the same email comes twice: reuse the existing customer and create a new onboarding record, even if the extracted document number differs.
>
> Both tables are written in: one transaction inside a single stored procedure.
>
> Normal forms, with one reason for each:
> - First: each column contains a single value, without repeating groups.
> - Second: all candidate keys contain a single column, so partial dependencies cannot exist.
> - Third: non-key columns depend on their table's key, without transitive dependencies. The email belongs to the customer, while the extracted values belong to the onboarding record.
>
> # Constraints
> - Third normal form. If my model breaks it, name the exact column.
> - No SQL yet. No extra tables or columns: if one is missing, ask me and name the requirement.
> - Do not write about denormalization or slow queries. I have no measurement for that.
>
> # Output
> 1. First, in this chat: each mistake in my model and the rule it breaks. Wait for my answer.
> 2. After I answer, the file with:
>    - a Mermaid erDiagram with types and keys;
>    - a table with column, constraint and reason;
>    - what happens when the same email comes twice.
>
> # Done when
> - The email, name, number, confidence and timestamp each live in exactly one place.
> - Every constraint has a decision or a requirement behind it.

### Prompt 14: Accept the corrections

Reply to the question "Do you accept the seven corrections as I propose them?"

> Accept all

### Prompt 15: Update the prompt log

Reply to the question "Add this session's prompts to PROMPTS.md?"

> Add them

## Session 4

- **Started:** 2027-01-02
- **Tool:** Claude Code
- **Model:** Claude Opus 5.6

### Prompt 16: Architecture diagram

> # Goal
> Draft docs/architecture.md: one diagram of the running system, from the browser to Azure and MySQL.
>
> # Context
> - @docs/decisions.md is final. D3, D5 to D9, D11, D12 and D14 to D16 define the architecture.
> - @docs/sequence.md and @docs/data-model.md are my approved design. They already have the order of the calls, every error and every column. Do not repeat them.
> - My parts, taken from those documents (part | where it runs | what it does | what it calls):
>   - Web page (Angular) | browser | sends the email and the image in one request, and shows loading, the result or the error | Middleware
>   - Middleware | Kyc.Api | allows 10 requests per minute from one IP address, and turns every error into Problem Details | OnboardingsController
>   - OnboardingsController | Kyc.Api | checks the email and the image, and answers 201 with the saved onboarding data | RegisterOnboarding
>   - RegisterOnboarding | Kyc.Core | asks for the extraction, rejects a field that is missing, unscored or below the threshold, keeps the lowest confidence, and asks to save | IDocumentExtractor and IOnboardingRepository
>   - IDocumentExtractor and IOnboardingRepository | Kyc.Core | interfaces that say what the rules need, without naming Azure or MySQL | the two classes below
>   - AzureDocumentExtractor | Kyc.Api | sends the image, waits 20 seconds at most, returns each field with its confidence, and asks Azure once to delete the copy | Azure Document Intelligence
>   - MySqlOnboardingRepository | Kyc.Api | calls the one stored procedure, and returns the ID and the timestamp | MySQL
> - Kyc.Api and Kyc.Core run together in one container on Railway. It also serves the web page (D12).
> - MySQL is another service on Railway, and Kyc.Api reaches it through the private network (D12). Draw it as one box: its tables are in docs/data-model.md. Azure is outside Railway.
>
> # Constraints
> - One Mermaid flowchart that GitHub can draw. No other diagram and no tables.
> - Use exactly the names of my list.
> - Three groups: the browser, Railway and Azure. Inside Railway, show Kyc.Api, Kyc.Core and MySQL.
> - Each arrow goes one way and has a short label.
> - Arrows are calls at run time, not references between projects. Say it in one line under the diagram.
> - Do not add parts, patterns or services. If one is missing, ask me and name the decision.
>
> # Output
> 1. First, in this chat: what my list misses or contradicts, each with the decision or the line of my design that proves it. Wait for my answer.
> 2. After I answer: the file, with the diagram and at most five lines of text.
>
> # Done when
> - I can follow one upload from the browser to Azure and to MySQL using only the arrows.
> - Kyc.Core reaches Azure and MySQL only through its two interfaces.

### Prompt 17: Answers to the open questions

Options chosen in reply to four questions.

D12 says Railway runs two services, but your three groups do not show the container. May I add a frame around Kyc.Api and Kyc.Core?

> Add the frame (Recommended)

An interface does not call a class: the class implements it. How should I draw the step from each interface to its class?

> Dotted, "implemented by" (Recommended)

Azure returns the first name and the last name separately. Which part joins them into full_name?

> RegisterOnboarding (Recommended)

D12 says the container also serves the web page, but no part in your list does it. How should the file show it?

> One line of text (Recommended)

### Prompt 18: Review of the draft

Written in Spanish and translated here, because everything in this repository is in English.

> I would only make three minor adjustments
>
> | Current | Proposed | Reason |
> | --- | --- | --- |
> | waits 20 seconds at most | 20-second analysis timeout | The 20 seconds correspond to the Azure analysis, not necessarily to the later deletion. |
> | stored procedure, private network | ADO.NET, stored procedure, private network | It also reflects the MySQL access technology chosen in D5. |
> | answers 201 | returns the HTTP response | The controller can respond with success or with an error. |
>
> You do have to implement Swagger, because it is a mandatory requirement. The local deletion and the rate limiting configuration can be resolved during the implementation, without changing the architecture.

### Prompt 19: Shorter boxes

> Reduce the text of some squares from the diagram please

### Prompt 20: Missing answer arrows

> Correction: It looks like you aren't using the arrows correctly. I cant see how the azure resource returns the data. Maybe there are more problems like that

### Prompt 21: Interface arrows

Reply to the question "Keep the two "implemented by" arrows solid, now that dotted means an answer?"

> Keep them solid

### Prompt 22: Update the prompt log

> update prompts md

## Session 5

> Create various identity documents, based on the Peruvian national ID (DNI), to cover different use cases. The folder must be called test-cards.

## Session 6

- **Started:** 2027-01-02
- **Tool:** Claude Code
- **Model:** Claude Opus 5.6

### Prompt 24: Project skeleton

> # Goal
> Create the empty structure of the solution. It must build and answer on /health. No business code yet.
>
> # Context
> - Review the design documentation @docs/ 
> -  @docs/architecture.md  gives the parts of each project. D1, D2, D3 and D12 in @docs/decisions.md  are final and @docs/sequence.md helps to understand it better.
> - backend/: solution Kyc with Kyc.Core (class library), Kyc.Api (Web API with controllers) and Kyc.Tests (xUnit). .NET 10.
> - frontend/: an Angular app named "frontend". In development it sends /api to http://localhost:5000 through a proxy.
> - In production one container serves the website and the API. Railway sets the port in the PORT variable.
> - .NET does not read .env by itself, so I need load-env.ps1 in the root to load it into my PowerShell session. A value can be inside double quotes: load it without the quotes.
>
> # Constraints
> - Use the official templates (dotnet new, ng new) and delete their sample code.
> - Kyc.Core references no project. Kyc.Api and Kyc.Tests reference Kyc.Core.
> - Angular: plain CSS, no router, no server-side rendering, no nested git repository.
> - The API always uses port 5000 on my computer.
> - .env.example: remove ALLOWED_ORIGIN and keep the other names without values.
> - Do not open .env. Test load-env.ps1 with a temporary file that has fake values, and then delete that file.
> - No other package.
>
> # Output
> 1. First: the commands you will run and the files you will edit, one line each. Wait for my answer.
> 2. After I answer: do it, and show the output of the checks below.
>
> # Done when
> - dotnet build backend ends with 0 warnings and 0 errors.
> - GET http://localhost:5000/health answers "Healthy".
> - npm run build works in frontend/, and the page shows only "Digital Onboarding".

The plan was approved without changes.

### Prompt 25: Dockerfile

> # Goal
> Add a Dockerfile and a .dockerignore in the root, to run the website and the API in one container.
>
> # Context
> - D12 and D17 in @docs/decisions.md. Railway builds this Dockerfile.
> - The API serves the built Angular files from wwwroot.
>
> # Constraints
> - Multi-stage: the final image has neither Node nor the .NET SDK.
> - Official images only. Run as a user that is not root.
> - .env, .git, docs, bin, obj, node_modules and dist never enter the image.
> - I do not have Docker on this computer. Do not say that you tested the build.
>
> # Output
> Both files, and one sentence for each stage that says why it exists.
>
> # Done when
> Every path in the Dockerfile exists in this repository or is created by an earlier stage. Show me how you checked it.

### Prompt 26: Update the prompt log

> Add the session to prompts.md
