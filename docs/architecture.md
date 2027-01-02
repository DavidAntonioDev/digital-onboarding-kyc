# Architecture of the running system

```mermaid
flowchart TB
    subgraph browser["Browser"]
        web["Web page (Angular)"]
    end

    subgraph railway["Railway"]
        subgraph container["One container"]
            subgraph api["Kyc.Api"]
                middleware["Middleware<br/>rate limit, request size limit,<br/>error format"]
                controller["OnboardingsController<br/>HTTP checks and response"]
                azureExtractor["AzureDocumentExtractor<br/>20-second analysis timeout"]
                mysqlRepository["MySqlOnboardingRepository"]
            end
            subgraph core["Kyc.Core"]
                register["RegisterOnboarding<br/>business rules"]
                extractor["IDocumentExtractor"]
                repository["IOnboardingRepository"]
            end
        end
        mysql["MySQL"]
    end

    subgraph azure["Azure"]
        intelligence["Azure Document Intelligence"]
    end

    web -->|"email and image, HTTPS"| middleware
    middleware -->|"allowed request"| controller
    controller -->|"checked email and image"| register
    register -->|"first, extract the document"| extractor
    register -->|"then, save the onboarding"| repository
    extractor -->|"implemented by"| azureExtractor
    repository -->|"implemented by"| mysqlRepository
    azureExtractor -->|"analyze the image,<br/>Azure SDK"| intelligence
    azureExtractor -->|"delete the copy"| intelligence
    mysqlRepository -->|"ADO.NET,<br/>stored procedure,<br/>private network"| mysql

    intelligence -.->|"fields and confidence"| azureExtractor
    azureExtractor -.->|"fields and confidence"| register
    mysql -.->|"ID and timestamp"| mysqlRepository
    mysqlRepository -.->|"ID and timestamp"| register
    register -.->|"saved onboarding data"| controller
    controller -.->|"HTTP response"| middleware
    middleware -.->|"result or error"| web
```

- Solid arrows are calls at run time, not references between projects: in the code, only `Kyc.Api` references `Kyc.Core` (D3).
- Dotted arrows are answers, and errors come back along them. Deleting the copy returns no data, so it has no answer.
- `Kyc.Api` also serves the web page, from the same address (D12), and the API documentation with Swagger UI at `/swagger` (R3.12).
- The rate limit uses the IP address in the `X-Real-IP` header, which Railway writes on every public request (D14). Without that header, as in local development, it uses the address of the connection.
- Not in [decisions.md](decisions.md): the 20-second timeout, the request size limit, the `X-Real-IP` header, Swagger UI, and that `RegisterOnboarding` joins the first and last name.
- The order of the calls and every error are in [sequence.md](sequence.md), and the tables are in [data-model.md](data-model.md).
