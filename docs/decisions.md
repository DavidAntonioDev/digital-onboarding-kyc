# Architecture decisions

**Project:** mini KYC proof of concept. A person enters an email and uploads an ID image. The system reads the name and document number, and stores them.

**Context:** one developer, 5 days, fictional data only.

**My priorities, in order:**

1. Remember the summary correctly.
2. Meet every requirement.
3. Finish in 5 days. Time limited.
4. Try to spend no money for this PoC.

---

## D1. Angular over React

**Status:** proposed

**Options considered:** Angular, React

**Decision:** Angular.

**My reason:** The app is one form with a file, one HTTP request and four states: idle, loading, result and error. Angular already includes forms, an HTTP client and dependency injection, so I do not spend time choosing libraries. I feel more comfortable with angular.

**What I give up:** A lighter first download. Angular also brings more structure than one screen needs.

**I would change it if:** the team already maintained React, or the form had to live inside another company's website.

**Advice received:**

---

## D2. .NET 10 over Python

**Status:** proposed

**Options considered:** .NET 10 with controllers, .NET 10 with Minimal APIs, Python with FastAPI

**Decision:** .NET 10 Web API with controllers.

**My reason:** An external service reads the document, so my backend does not run any AI model. Its work is to validate the file, call the service, handle errors and store the result. ASP.NET Core covers that, and the compiler catches type errors early. Controllers also make it easy to show where HTTP ends and business rules begin. I am more familiar with .NET

**What I give up:** Python's AI libraries, and the shorter code of Minimal APIs.

**I would change it if:** I had to run my own OCR model. I would add a small Python service for that part and keep the API.

**Advice received:**

---

## D3. Monolith with a separate core over microservices

**Status:** proposed

**Options considered:** everything in the controller, two projects, four projects (Clean Architecture), microservices

**Decision:** One API to deploy, split into two projects. `Kyc.Core` holds the business rules. `Kyc.Api` holds HTTP, Azure and MySQL.

**My reason:** I have one use case and one developer. Two projects let me test the rules without starting the API or calling Azure. More projects or services would add work without solving a problem I have. 

**What I give up:** I cannot scale or deploy each part separately.

**I would change it if:** reading documents used too much memory or slowed down the rest. I would move only that part to a worker with a queue.

**Advice received:**

---

## D4. MySQL over SQL Server

**Status:** proposed

**Options considered:** MySQL, SQL Server

**Decision:** MySQL.

**My reason:** SQL Server on Linux needs at least 2 GB of memory, and my free Railway plan gives up to 1 GB per service. MySQL fits, and Railway offers it ready to use. It has what I need: transactions, constraints, indexes and stored procedures. Im more familiar with MySQL.

**What I give up:** SQL Server features such as Always Encrypted, which hides sensitive columns even from the database administrator.

**I would change it if:** the bank already used SQL Server, or required that level of encryption.

**Advice received:**

---

## D5. Write only through a stored procedure

**Status:** proposed

**Options considered:** ADO.NET and Entity Framework Core for executing stored procedures.

**Decision:** The API saves each onboarding record by calling one stored procedure using ADO.NET and parameterized inputs.

**My reason:** The challenge requires a stored procedure. ADO.NET allows me to meet this requirement without introducing an unnecessary ORM. The database user will only have permission to execute the procedure, without direct access to the tables.

**What I give up:** SQL logic is harder to test than C#. For that reason, the procedure only stores data, and the business rules stay in `Kyc.Core`.

**I would change it if:** persistence or querying operations became complex enough to justify introducing an ORM.

**Advice received:** 

---

## D6. Azure Document Intelligence over Gemini Flash

**Status:** proposed, depends on a test with three sample cards

**Options considered:** Azure Document Intelligence, Gemini Flash, AWS Rekognition, a free OCR library

**Decision:** Azure Document Intelligence, behind an interface called `IDocumentExtractor`. Gemini Flash is my plan B.

**My reason:** Azure has a model made for identity documents. It returns the name and number in separate fields, each with a confidence score. I can use that score to reject a doubtful reading instead of storing a wrong value.

**What I give up:** Gemini is simpler to set up and adapts to any layout with one prompt. Also, Microsoft does not name Peru in its supported documents, so I must test it myself.

**I would change it if:** the test failed, or Azure returned wrong data with high confidence. The interface lets me change the provider without touching the business rules.

**Advice received:**

---

## D7. Official Azure library over direct HTTP calls

**Status:** proposed

**Options considered:** official Azure library, `HttpClient`, an AI framework

**Decision:** The official Azure library for .NET.

**My reason:** Azure does not answer at once: I send the image and then ask until the result is ready. The library already handles that wait, the retries and the typed fields. Writing it myself would be more code to test.

**What I give up:** 

**I would change it if:** I moved to a provider that answers in a single, simple call.

**Advice received:**

---

## D8. Synchronous response over a queue

**Status:** proposed

**Options considered:** synchronous response, queue with workers

**Decision:** The person uploads the image and gets the result in the same request.

**My reason:** Reading one document should take a few seconds, so the person can wait. One single path is easier to build, test and debug. A queue would add another service, a status for each job and repeated calls from the screen.

**What I give up:** If Azure fails or takes too long, the person has to try again. A queue could retry by itself.

**I would change it if:** Performance is affected.

**Advice received:**

---

## D9. Do not store the image

**Status:** proposed

**Options considered:** no storage, private file storage, image inside the database

**Decision:** I use the image to read the data and then discard it. I only store the email, the extracted data and the timestamp.

**My reason:** The challenge does not ask me to keep the image. A photo of an ID can be used to impersonate someone, and nobody can steal from my system what I do not store. This is called data minimization.

**What I give up:** I cannot process the image again or review it later if there is a doubt.

**I would change it if:** a person had to review doubtful cases, or the law required keeping the image. I would store it encrypted, with limited access and a deletion date.

**Advice received:**

---

## D10. Show "Extraction completed" instead of "Verified"

**Status:** proposed

**Options considered:** "Verified" as in the mockup, "Number confirmed" with additional validation, and "Extraction completed" with reading confidence.

**Decision:** The screen displays "Extraction completed" alongside the extracted data and the OCR reading confidence.

**My reason:** Successfully extracting data from an identity document does not prove its authenticity or ownership. Displaying "Extraction completed" accurately represents what the system does without introducing unnecessary validation logic.

**What I give up:** The system does not independently validate the extracted document number or verify the document's authenticity. The challenge does not require these capabilities.

**I would change it if:** the project required document authenticity or identity verification beyond OCR-based data extraction.

**Advice received:**

---

## D11. One standard error format

**Status:** proposed

**Options considered:** Problem Details (RFC 9457), my own format, status 200 with an error field

**Decision:** Every API error uses Problem Details, with the correct HTTP status code.

**My reason:** It is a standard and .NET already includes it. The frontend always reads the same fields, and the person gets a clear message, for example when the file type is not supported or the image is blurry. Returning 200 for an error would hide failures from logs and alerts.

**What I give up:** Some freedom, because I have to follow the structure of the standard.

**I would change it if:** the company already had its own error format.

**Advice received:**

---

## D12. Railway over AWS or Azure

**Status:** proposed

**Options considered:** Railway, Azure, AWS

**Decision:** Railway for the website, the API and the database.

**My reason:** I need the three parts online quickly and at no cost. Railway deploys them from GitHub in one project, with HTTPS and a private network. In 5 days, my time is more limited than computing power.

**What I give up:** Railway has no region in South America, and it offers fewer services than AWS or Azure.

**I would change it if:** the system handled real customer data or needed a service agreement. I would move to Azure or AWS, in a region closer to the users.

**Advice received:**

---

## D13. One repository with short branches

**Status:** proposed

**Options considered:** one repository, two repositories, GitFlow

**Decision:** One public repository for the frontend, the backend and the SQL. I use GitHub Flow: `main` is always ready to deploy, and each change has its own short branch.

**My reason:** I work alone and have one version online. I can change the API and the screen in the same pull request, and the committee only needs one link. GitFlow is useful for maintaining several versions, and I do not have that problem.

**What I give up:** One change could deploy both the website and the API.

**I would change it if:** different teams worked on each part and released at different times.

**Advice received:**

---

## D14. Simple password-protected demo access

**Status:** proposed

**Options considered:** no login, a shared password with cookie authentication, and an identity provider.

**Decision:** The application uses a shared password validated by the backend and cookie-based authentication provided by ASP.NET Core.

**My reason:** Although the challenge does not require authentication, restricting access helps protect the Azure service quota. A shared password provides basic access control without introducing user accounts, JWT, roles, or an identity provider. The password is configured through an environment variable on the backend. Rate limiting remains in place.

**What I give up:** The system cannot identify individual users or manage individual access permissions. This solution is intended only to protect the proof of concept.

**I would change it if:** the application required individual user accounts, identity verification, operator roles, or auditability.

**Advice received:**

---

