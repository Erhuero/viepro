# ViePro Technical Architecture - Lucidchart Import Guide

## Mermaid Format (Importable into Lucidchart)

```mermaid
graph TB
    subgraph "Client Layer"
        WEB[Web App<br/>Next.js 14]
        MOBILE[Mobile App<br/>React Native]
        ADMIN[Admin Dashboard<br/>Next.js]
    end
    
    subgraph "API Gateway"
        GATEWAY[Kong/Nginx<br/>Rate Limiting<br/>JWT Auth<br/>SSL/TLS]
    end
    
    subgraph "Application Layer - Spring Boot 3.1.5"
        AUTH[Auth Service<br/>JWT Generation<br/>2FA]
        DOC[Document Service<br/>Certificate Creation<br/>Validation]
        USER[User Service<br/>CRUD Operations<br/>Profile Management]
        BLOCKCHAIN[Blockchain Service<br/>Stellar/Soroban<br/>LOAM SDK]
        IPFS_SVC[IPFS Service<br/>File Upload<br/>CID Generation]
    end
    
    subgraph "Stellar/Soroban Integration"
        LOAM[LOAM SDK/CLI<br/>Contract Deployment<br/>Function Invocation]
        SOROBAN[Soroban Client<br/>Java SDK<br/>RPC Client]
        CONTRACT[Smart Contract<br/>CertificateRegistry<br/>Rust/WASM]
        STELLAR[Stellar Network<br/>Testnet/Mainnet<br/>Horizon API<br/>Soroban RPC]
    end
    
    subgraph "Data Layer"
        PG[(PostgreSQL<br/>Multi-tenant<br/>Master/Replica)]
        REDIS[(Redis Cache<br/>Sessions<br/>Hot Data)]
        IPFS_CLUSTER[(IPFS Cluster<br/>3 Nodes<br/>15TB Storage)]
    end
    
    subgraph "External Services"
        INSEE[INSEE API<br/>SIRET Validation]
        MONITOR[Monitoring<br/>Prometheus<br/>Grafana]
    end
    
    WEB --> GATEWAY
    MOBILE --> GATEWAY
    ADMIN --> GATEWAY
    
    GATEWAY --> AUTH
    GATEWAY --> DOC
    GATEWAY --> USER
    
    DOC --> BLOCKCHAIN
    DOC --> IPFS_SVC
    
    BLOCKCHAIN --> LOAM
    LOAM --> SOROBAN
    SOROBAN --> CONTRACT
    CONTRACT --> STELLAR
    
    IPFS_SVC --> IPFS_CLUSTER
    
    AUTH --> PG
    DOC --> PG
    USER --> PG
    
    AUTH --> REDIS
    DOC --> REDIS
    
    DOC --> INSEE
    
    AUTH --> MONITOR
    DOC --> MONITOR
    BLOCKCHAIN --> MONITOR
```

---

## Component List for Manual Creation in Lucidchart

### 1. CLIENT LAYER Components
- **Web Application (Next.js 14)**
  - Type: Rectangle
  - Color: Light Blue
  - Properties: SSR/SSG, API Routes, React 18
  
- **Mobile App (React Native)**
  - Type: Rectangle
  - Color: Light Blue
  - Properties: Native Bridge, Push Notifications, Offline Mode
  
- **Admin Dashboard (Next.js)**
  - Type: Rectangle
  - Color: Light Blue
  - Properties: Analytics, User Management, Monitoring

### 2. API GATEWAY
- **Kong/Nginx**
  - Type: Hexagon
  - Color: Orange
  - Properties: Rate Limiting, JWT Auth, CORS, SSL/TLS

### 3. APPLICATION LAYER
- **Auth Service**
  - Type: Rectangle
  - Color: Green
  - Properties: JWT Generation, 2FA, OAuth2
  
- **Document Service**
  - Type: Rectangle
  - Color: Green
  - Properties: Certificate Creation, Validation, Chain Query
  
- **User Service**
  - Type: Rectangle
  - Color: Green
  - Properties: CRUD Users, Profile Management, Permissions
  
- **Blockchain Service**
  - Type: Rectangle
  - Color: Purple
  - Properties: LOAM SDK, Soroban Client, Contract Deploy, Transaction Sign
  
- **IPFS Service**
  - Type: Rectangle
  - Color: Green
  - Properties: File Upload, CID Generation, Pin Management

### 4. STELLAR/SOROBAN INTEGRATION
- **LOAM SDK/CLI**
  - Type: Rectangle
  - Color: Gold
  - Properties: Contract Deployment, Function Invocation, Event Subscription, Key Management
  
- **Soroban Client (Java SDK)**
  - Type: Rectangle
  - Color: Gold
  - Properties: Horizon API Client, Soroban RPC Client, Transaction Builder, XDR Encoding
  
- **Smart Contract: CertificateRegistry**
  - Type: Cylinder
  - Color: Gold
  - Properties: Rust/WebAssembly, Functions (add_certificate, get_certificate, verify, revoke), Events
  
- **Stellar Network**
  - Type: Cloud
  - Color: Gold
  - Properties: Testnet/Mainnet, Soroban RPC Server, Horizon API, Stellar Core

### 5. DATA LAYER
- **PostgreSQL**
  - Type: Cylinder
  - Color: Blue
  - Properties: Multi-tenant, Master/Replica, Schema per Tenant
  
- **Redis Cache**
  - Type: Cylinder
  - Color: Red
  - Properties: Sessions, Hot Data, Rate Limits, Tenant Cache, Clustering
  
- **IPFS Cluster**
  - Type: Cylinder
  - Color: Teal
  - Properties: 3 Nodes, 15TB Storage, Gateway Port 8080, Replication

### 6. EXTERNAL SERVICES
- **INSEE API**
  - Type: Cloud
  - Color: Gray
  - Properties: SIRET Validation, Company Data, Auto-fill
  
- **Monitoring (Prometheus)**
  - Type: Cloud
  - Color: Gray
  - Properties: Metrics, Alerts, Dashboards

---

## Connection Flow (Data Flow Diagram)

### Certificate Creation Flow

```
1. User (Certifier)
   ↓
2. POST /api/documents {metadata, file}
   ↓
3. Document Service
   ├─► Validate SIRET (INSEE API)
   ├─► Upload PDF to IPFS → Returns CID
   ├─► Prepare Certificate Data
   ├─► Call LOAM SDK → invoke add_certificate()
   ├─► Soroban Transaction → Sign with Service Key
   ├─► Submit to Stellar Network
   ├─► Wait for Confirmation → Poll Horizon API
   ├─► Listen for Events → CertificateAdded event
   ├─► Save to PostgreSQL
   └─► Return Response {document_id, transaction_hash, cert_id, ipfs_cid}
```

---

## Stellar Integration Details for Lucidchart

### Smart Contract Functions (Add as Text Boxes)

```
CertificateRegistry Contract (Rust/WASM)

Functions:
- add_certificate(beneficiary, metadata, ipfs_cid, issuer, timestamp) → cert_id
- get_certificate(cert_id) → Certificate
- verify_certificate(cert_id, hash) → bool
- revoke_certificate(cert_id, reason) → void
- list_certificates_by_beneficiary(address) → Certificate[]

Events:
- CertificateAdded(cert_id, beneficiary, timestamp)
- CertificateRevoked(cert_id, reason)
```

### LOAM Integration Points (Add as Process Boxes)

```
1. Contract Deployment
   - LOAM CLI: deploy contract
   - Compile Rust → WASM
   - Deploy to Stellar Network
   - Store Contract ID

2. Function Invocation
   - Prepare function call
   - Build transaction
   - Sign with service key
   - Submit via Soroban RPC

3. Event Listening
   - Subscribe to contract events
   - Parse event data
   - Update database

4. Key Management
   - Generate service account keypair
   - Encrypt and store in Vault/KMS
   - Multi-signature support
```

---

## Technology Stack Legend (Add to Lucidchart)

```
Frontend:
- Next.js 14 (React 18, TypeScript)
- Tailwind CSS
- React Query
- Zustand

Backend:
- Spring Boot 3.1.5 (Java 21)
- Spring Security (JWT)
- Spring Data JPA
- MapStruct
- WebFlux

Blockchain:
- Stellar Network
- Soroban (Smart Contracts)
- LOAM SDK/CLI
- Stellar Java SDK
- Soroban RPC Client

Storage:
- PostgreSQL 16
- Redis 7
- IPFS Cluster

Infrastructure:
- Docker Compose
- Nginx
- Prometheus + Grafana
```

---

## Security Architecture (Add as Separate Layer)

```
Security Layers:

1. Network Layer
   - SSL/TLS Encryption
   - VPN for Private Services
   - Firewall Rules

2. Application Layer
   - JWT Token Authentication
   - Role-Based Access Control (RBAC)
   - Data Encryption at Rest (AES-256)
   - Input Validation & Sanitization

3. Blockchain Layer
   - Private Key Encryption (HSM/Vault)
   - Multi-signature Support
   - Transaction Signing (Service Account)

4. Data Layer
   - Encrypted Database Fields
   - Tenant Isolation (Schema per Tenant)
   - Audit Logging
```

---

## Deployment Architecture (Add as Separate Diagram)

```
Production Environment:

Load Balancer (Nginx)
├── Frontend Instances (3x)
└── Backend Instances (3x)
    ├── PostgreSQL Master
    ├── PostgreSQL Replica
    ├── Redis Cluster
    ├── IPFS Cluster (3 nodes)
    └── Stellar Network Connection
        ├── Soroban RPC (Testnet/Mainnet)
        └── Horizon API

Monitoring Stack
├── Prometheus
├── Grafana
└── AlertManager
```

---

## Instructions for Lucidchart Import

### Option 1: Import Mermaid Diagram
1. Open Lucidchart
2. Go to File → Import
3. Select "Mermaid" format
4. Paste the Mermaid code from above
5. Lucidchart will auto-generate the diagram

### Option 2: Manual Creation
1. Use the Component List above to create shapes
2. Use the Connection Flow to draw arrows
3. Add labels and properties from the details
4. Group components by layer (Client, Application, Data, etc.)
5. Use color coding as specified

### Option 3: Import from Image
1. Export the Mermaid diagram as PNG/SVG
2. Import image into Lucidchart
3. Trace over it to create editable shapes

---

## Key Integration Points to Highlight

1. **LOAM SDK Integration**
   - Show connection between Blockchain Service and LOAM SDK
   - Highlight contract deployment process
   - Show function invocation flow

2. **Soroban Contract Interaction**
   - Detail the contract structure
   - Show event emission
   - Highlight transaction flow

3. **Stellar Network Connection**
   - Show RPC connection
   - Highlight Horizon API usage
   - Show network selection (Testnet/Mainnet)

4. **Data Flow**
   - Certificate creation end-to-end
   - IPFS upload → Blockchain → Database
   - Event listening and processing

---

## Additional Notes for Presentation

- **Scalability**: Show horizontal scaling with multiple instances
- **Security**: Highlight encryption at multiple layers
- **Monitoring**: Show observability stack
- **Multi-tenancy**: Show tenant isolation in database
- **Blockchain Benefits**: Immutability, transparency, verification

---

## Stellar Soroban Integration Flow (Detailed for Auditors)

### Complete Transaction Lifecycle

```
┌─────────────────────────────────────────────────────────────────────┐
│              STELLAR SOROBAN CERTIFICATE LIFECYCLE                  │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│  Phase 1: Certificate Creation Request                             │
│  ┌─────────────────────────────────────────────────────────────┐  │
│  │  User submits certificate via web interface                  │  │
│  │  → POST /api/documents {metadata, file}                      │  │
│  └─────────────────────────────────────────────────────────────┘  │
│                                                                     │
│  Phase 2: IPFS Storage                                              │
│  ┌─────────────────────────────────────────────────────────────┐  │
│  │  Document uploaded to IPFS                                   │  │
│  │  → Returns: IPFS CID (QmXXX...)                               │  │
│  │  → File stored in distributed network                         │  │
│  └─────────────────────────────────────────────────────────────┘  │
│                                                                     │
│  Phase 3: Soroban Transaction Preparation                          │
│  ┌─────────────────────────────────────────────────────────────┐  │
│  │  Backend prepares transaction:                               │  │
│  │  - Contract Address (CertificateRegistry)                    │  │
│  │  - Function: add_certificate()                               │  │
│  │  - Arguments:                                                 │  │
│  │    * beneficiary_address (Stellar Address)                   │  │
│  │    * metadata (JSON string)                                  │  │
│  │    * ipfs_cid (String)                                       │  │
│  │    * issuer_address (Stellar Address)                        │  │
│  │    * timestamp (u64)                                         │  │
│  └─────────────────────────────────────────────────────────────┘  │
│                                                                     │
│  Phase 4: Transaction Signing                                       │
│  ┌─────────────────────────────────────────────────────────────┐  │
│  │  Service Account Keypair signs transaction                   │  │
│  │  - Private key stored securely (AWS Secrets/Vault)           │  │
│  │  - Transaction XDR encoded                                   │  │
│  │  - Network passphrase included                               │  │
│  └─────────────────────────────────────────────────────────────┘  │
│                                                                     │
│  Phase 5: Soroban RPC Submission                                   │
│  ┌─────────────────────────────────────────────────────────────┐  │
│  │  Transaction sent to Soroban RPC Server                      │  │
│  │  - Endpoint: https://soroban-testnet.stellar.org             │  │
│  │  - Method: sendTransaction                                   │  │
│  │  - Returns: Transaction Hash                                 │  │
│  └─────────────────────────────────────────────────────────────┘  │
│                                                                     │
│  Phase 6: Stellar Network Processing                               │
│  ┌─────────────────────────────────────────────────────────────┐  │
│  │  Stellar Core processes transaction                          │  │
│  │  - Validates signature                                       │  │
│  │  - Executes contract function                                │  │
│  │  - Stores certificate data in contract storage                │  │
│  │  - Emits CertificateAdded event                              │  │
│  └─────────────────────────────────────────────────────────────┘  │
│                                                                     │
│  Phase 7: Event Processing                                         │
│  ┌─────────────────────────────────────────────────────────────┐  │
│  │  Backend listens for events                                  │  │
│  │  - Subscribes to contract events via WebSocket               │  │
│  │  - Parses CertificateAdded event                             │  │
│  │  - Extracts certificate_id from event                        │  │
│  └─────────────────────────────────────────────────────────────┘  │
│                                                                     │
│  Phase 8: Database Persistence                                     │
│  ┌─────────────────────────────────────────────────────────────┐  │
│  │  Certificate data saved to PostgreSQL                        │  │
│  │  - Links on-chain data with off-chain metadata              │  │
│  │  - Stores transaction hash for verification                   │  │
│  │  - Maintains referential integrity                           │  │
│  └─────────────────────────────────────────────────────────────┘  │
│                                                                     │
└─────────────────────────────────────────────────────────────────────┘
```

### Verification Process

```
┌─────────────────────────────────────────────────────────────────────┐
│                    CERTIFICATE VERIFICATION                        │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│  Step 1: Retrieve Certificate Data                                 │
│  ┌─────────────────────────────────────────────────────────────┐  │
│  │  Query PostgreSQL for certificate metadata                  │  │
│  │  - Get onchain_hash (transaction hash)                     │  │
│  │  - Get ipfs_cid                                             │  │
│  │  - Get certificate_id                                       │  │
│  └─────────────────────────────────────────────────────────────┘  │
│                                                                     │
│  Step 2: Query Soroban Contract                                    │
│  ┌─────────────────────────────────────────────────────────────┐  │
│  │  Call get_certificate(certificate_id)                       │  │
│  │  - Retrieve stored metadata from contract                   │  │
│  │  - Verify certificate exists and not revoked                │  │
│  └─────────────────────────────────────────────────────────────┘  │
│                                                                     │
│  Step 3: Verify IPFS Content                                        │
│  ┌─────────────────────────────────────────────────────────────┐  │
│  │  Fetch file from IPFS using CID                              │  │
│  │  - Calculate file hash                                      │  │
│  │  - Compare with stored hash                                 │  │
│  └─────────────────────────────────────────────────────────────┘  │
│                                                                     │
│  Step 4: Cross-Reference Data                                       │
│  ┌─────────────────────────────────────────────────────────────┐  │
│  │  Verify consistency:                                         │  │
│  │  - On-chain metadata matches database                       │  │
│  │  - IPFS CID matches contract storage                        │  │
│  │  - Transaction hash verifiable on Stellar                   │  │
│  └─────────────────────────────────────────────────────────────┘  │
│                                                                     │
│  Result: Certificate authenticity confirmed                        │
│                                                                     │
└─────────────────────────────────────────────────────────────────────┘
```

---

**Export Format**: This document can be used to create a comprehensive technical architecture diagram in Lucidchart that demonstrates deep understanding of Stellar/Soroban integration via LOAM.
