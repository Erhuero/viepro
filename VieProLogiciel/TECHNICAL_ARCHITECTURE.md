# ViePro - Technical Architecture
## Stellar/Soroban Integration with LOAM

---

## Architecture Overview

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                        VIE PRO - TECHNICAL ARCHITECTURE                     │
│              Multi-Tenant Certificate Management Platform                   │
│              with Stellar Blockchain Integration (LOAM/Soroban)            │
└─────────────────────────────────────────────────────────────────────────────┘
```

---

## Component Diagram

### 1. CLIENT LAYER (Frontend)

```
┌─────────────────────────────────────────────────────────────────────────┐
│                          CLIENT APPLICATIONS                            │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  ┌──────────────────┐  ┌──────────────────┐  ┌──────────────────┐    │
│  │  Web Application │  │  Mobile App       │  │  Admin Dashboard │    │
│  │  (Next.js 14)    │  │  (React Native)   │  │  (Next.js)        │    │
│  │                  │  │                  │  │                   │    │
│  │  - SSR/SSG       │  │  - Native Bridge  │  │  - Analytics      │    │
│  │  - API Routes    │  │  - Push Notif     │  │  - User Mgmt      │    │
│  │  - React 18     │  │  - Offline Mode   │  │  - Monitoring     │    │
│  └────────┬─────────┘  └────────┬─────────┘  └────────┬─────────┘    │
│           │                      │                      │              │
│           └──────────────────────┼──────────────────────┘              │
│                                  │                                      │
│                                  ▼                                      │
│                          ┌──────────────┐                              │
│                          │  API Gateway  │                              │
│                          │  (Kong/Nginx) │                              │
│                          │               │                              │
│                          │  - Rate Limit │                              │
│                          │  - JWT Auth   │                              │
│                          │  - CORS        │                              │
│                          │  - SSL/TLS     │                              │
│                          └───────┬────────┘                              │
└──────────────────────────────────┼──────────────────────────────────────┘
                                   │
                                   │ HTTPS/REST
                                   │
                                   ▼
```

### 2. APPLICATION LAYER (Backend Services)

```
┌─────────────────────────────────────────────────────────────────────────┐
│                      APPLICATION SERVICES LAYER                        │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  ┌──────────────────────────────────────────────────────────────────┐  │
│  │              SPRING BOOT 3.1.5 (Java 21)                         │  │
│  │              Microservices Architecture                          │  │
│  ├──────────────────────────────────────────────────────────────────┤  │
│  │                                                                  │  │
│  │  ┌─────────────────┐  ┌─────────────────┐  ┌─────────────────┐│  │
│  │  │  Auth Service   │  │  Document Service│  │  User Service    ││  │
│  │  │                 │  │                  │  │                  ││  │
│  │  │  - JWT Gen      │  │  - Create Cert   │  │  - CRUD Users    ││  │
│  │  │  - 2FA          │  │  - Validate       │  │  - Profile Mgmt  ││  │
│  │  │  - OAuth2      │  │  - Query Chain   │  │  - Permissions   ││  │
│  │  └────────┬───────┘  └────────┬──────────┘  └────────┬─────────┘│  │
│  │           │                   │                       │          │  │
│  │           └───────────────────┼───────────────────────┘          │  │
│  │                               │                                   │  │
│  │                               ▼                                   │  │
│  │                    ┌──────────────────────┐                      │  │
│  │                    │  Blockchain Service  │                      │  │
│  │                    │  (Stellar/Soroban)  │                      │  │
│  │                    │                      │                      │  │
│  │                    │  - LOAM SDK          │                      │  │
│  │                    │  - Soroban Client    │                      │  │
│  │                    │  - Contract Deploy    │                      │  │
│  │                    │  - Transaction Sign │                      │  │
│  │                    │  - Event Listening   │                      │  │
│  │                    └──────────┬───────────┘                      │  │
│  │                               │                                   │  │
│  │                               ▼                                   │  │
│  │                    ┌──────────────────────┐                      │  │
│  │                    │  IPFS Service       │                      │  │
│  │                    │                      │                      │  │
│  │                    │  - File Upload       │                      │  │
│  │                    │  - CID Generation    │                      │  │
│  │                    │  - Pin Management    │                      │  │
│  │                    └──────────────────────┘                      │  │
│  │                                                                  │  │
│  └──────────────────────────────────────────────────────────────────┘  │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### 3. STELLAR/SOROBAN INTEGRATION LAYER (Detailed)

```
┌─────────────────────────────────────────────────────────────────────────┐
│              STELLAR BLOCKCHAIN INTEGRATION (LOAM/SOROBAN)            │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  ┌─────────────────────────────────────────────────────────────────┐  │
│  │                    LOAM INTEGRATION LAYER                       │  │
│  ├─────────────────────────────────────────────────────────────────┤  │
│  │                                                                 │  │
│  │  ┌──────────────────────────────────────────────────────────┐ │  │
│  │  │  LOAM CLI / SDK                                           │ │  │
│  │  │  - Contract Deployment                                    │ │  │
│  │  │  - Function Invocation                                    │ │  │
│  │  │  - Event Subscription                                     │ │  │
│  │  │  - Key Management                                         │ │  │
│  │  └───────────────┬──────────────────────────────────────────┘ │  │
│  │                  │                                            │  │
│  │                  ▼                                            │  │
│  │  ┌──────────────────────────────────────────────────────────┐ │  │
│  │  │  Soroban Client (Java SDK)                               │ │  │
│  │  │  - Horizon API Client                                    │ │  │
│  │  │  - Soroban RPC Client                                    │ │  │
│  │  │  - Transaction Builder                                    │ │  │
│  │  │  - XDR Encoding/Decoding                                  │ │  │
│  │  └───────────────┬──────────────────────────────────────────┘ │  │
│  │                  │                                            │  │
│  │                  ▼                                            │  │
│  │  ┌──────────────────────────────────────────────────────────┐ │  │
│  │  │  Smart Contract: CertificateRegistry (Rust/WebAssembly) │ │  │
│  │  │                                                          │ │  │
│  │  │  Functions:                                              │ │  │
│  │  │  - add_certificate(beneficiary, metadata, ipfs_cid)     │ │  │
│  │  │  - get_certificate(cert_id)                             │ │  │
│  │  │  - verify_certificate(cert_id, hash)                    │ │  │
│  │  │  - revoke_certificate(cert_id)                          │ │  │
│  │  │  - list_certificates_by_beneficiary(address)            │ │  │
│  │  │                                                          │ │  │
│  │  │  Events:                                                 │ │  │
│  │  │  - CertificateAdded(cert_id, beneficiary, timestamp)   │ │  │
│  │  │  - CertificateRevoked(cert_id, reason)                 │ │  │
│  │  └───────────────┬──────────────────────────────────────────┘ │  │
│  │                  │                                            │  │
│  │                  ▼                                            │  │
│  │  ┌──────────────────────────────────────────────────────────┐ │  │
│  │  │  Stellar Network (Testnet/Mainnet)                      │ │  │
│  │  │  - Soroban RPC Server                                    │ │  │
│  │  │  - Horizon API                                           │ │  │
│  │  │  - Stellar Core                                          │ │  │
│  │  └──────────────────────────────────────────────────────────┘ │  │
│  │                                                                 │  │
│  └─────────────────────────────────────────────────────────────────┘  │
│                                                                         │
│  ┌─────────────────────────────────────────────────────────────────┐  │
│  │                    KEY MANAGEMENT                               │  │
│  ├─────────────────────────────────────────────────────────────────┤  │
│  │  - Service Account Keypair (Stellar SDK)                      │  │
│  │  - Encrypted Key Storage (Vault/AWS KMS)                      │  │
│  │  - Multi-signature Support (for enterprise)                    │  │
│  └─────────────────────────────────────────────────────────────────┘  │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### 4. DATA LAYER

```
┌─────────────────────────────────────────────────────────────────────────┐
│                           DATA PERSISTENCE LAYER                       │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  ┌──────────────────┐  ┌──────────────────┐  ┌──────────────────┐   │
│  │  PostgreSQL      │  │  Redis Cache      │  │  IPFS Cluster    │   │
│  │  (Multi-tenant)  │  │                   │  │  (Private)       │   │
│  │                  │  │                  │  │                   │   │
│  │  - Users          │  │  - Sessions       │  │  - File Storage   │   │
│  │  - Documents      │  │  - Hot Data        │  │  - CID Index      │   │
│  │  - Structures    │  │  - Rate Limits     │  │  - Replication    │   │
│  │  - Transactions  │  │  - Tenant Cache    │  │  - Pin Service    │   │
│  │  - Audit Logs    │  │                   │  │                   │   │
│  │                  │  │  Clustering:      │  │  Nodes: 3          │   │
│  │  Schema per       │  │  - Sentinel       │  │  Storage: 15TB    │   │
│  │  Tenant           │  │  - Replication    │  │  Gateway: 8080    │   │
│  │                  │  │                   │  │                   │   │
│  │  Master/Replica  │  │                   │  │                   │   │
│  └──────────────────┘  └──────────────────┘  └──────────────────┘   │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### 5. EXTERNAL SERVICES

```
┌─────────────────────────────────────────────────────────────────────────┐
│                         EXTERNAL SERVICES                              │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  ┌──────────────────┐  ┌──────────────────┐  ┌──────────────────┐   │
│  │  INSEE API       │  │  Stellar Network  │  │  Monitoring      │   │
│  │  (SIRET)         │  │  (Public)         │  │  (Prometheus)     │   │
│  │                  │  │                  │  │                   │   │
│  │  - Company Data  │  │  - Testnet        │  │  - Metrics        │   │
│  │  - Validation    │  │  - Mainnet        │  │  - Alerts         │   │
│  │  - Auto-fill     │  │  - Horizon API    │  │  - Dashboards     │   │
│  └──────────────────┘  │  - Soroban RPC     │  └──────────────────┘   │
│                       └──────────────────┘                            │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

---

## Data Flow: Certificate Creation Process

```
┌──────────┐
│  User    │
│ (Certifier)
└────┬─────┘
     │
     │ 1. POST /api/documents
     │    { metadata, file }
     ▼
┌─────────────────────┐
│  Document Service   │
│  (Spring Boot)      │
└────┬────────────────┘
     │
     ├─► 2. Validate SIRET (INSEE API)
     │
     ├─► 3. Upload PDF to IPFS
     │    └─► Returns: CID (QmXXX...)
     │
     ├─► 4. Prepare Certificate Data
     │    {
     │      beneficiary: "address",
     │      metadata: {...},
     │      ipfs_cid: "QmXXX...",
     │      timestamp: 1234567890
     │    }
     │
     ├─► 5. Call LOAM SDK
     │    └─► LOAM CLI: invoke add_certificate()
     │
     ├─► 6. Soroban Transaction
     │    └─► Sign with Service Key
     │    └─► Submit to Stellar Network
     │
     ├─► 7. Wait for Confirmation
     │    └─► Poll Horizon API
     │    └─► Extract Transaction Hash
     │
     ├─► 8. Listen for Events
     │    └─► CertificateAdded event
     │    └─► Extract cert_id
     │
     ├─► 9. Save to PostgreSQL
     │    {
     │      id: 123,
     │      ipfs_cid: "QmXXX...",
     │      onchain_hash: "0xABC...",
     │      cert_id: 456,
     │      beneficiary_id: 789
     │    }
     │
     └─► 10. Return Response
          {
            document_id: 123,
            transaction_hash: "0xABC...",
            cert_id: 456,
            ipfs_cid: "QmXXX..."
          }
```

---

## Stellar/Soroban Integration Details

### Smart Contract Structure

```rust
// CertificateRegistry.sor (Soroban Contract)
pub struct CertificateRegistry;

#[contractimpl]
impl CertificateRegistry {
    pub fn add_certificate(
        env: Env,
        beneficiary: Address,
        metadata: String,
        ipfs_cid: String,
        issuer: Address,
        timestamp: u64
    ) -> Result<u64, Error> {
        // Store certificate
        // Emit event
        // Return certificate ID
    }

    pub fn get_certificate(env: Env, cert_id: u64) -> Result<Certificate, Error> {
        // Retrieve certificate data
    }

    pub fn verify_certificate(env: Env, cert_id: u64, hash: Bytes) -> Result<bool, Error> {
        // Verify certificate integrity
    }

    pub fn revoke_certificate(env: Env, cert_id: u64, reason: String) -> Result<(), Error> {
        // Mark certificate as revoked
    }
}
```

### LOAM Integration Code (Java)

```java
// StellarService.java
@Service
public class StellarCertificateService {
    
    private final SorobanRpcClient sorobanClient;
    private final KeyPair serviceKeyPair;
    private final String contractId;
    
    public TransactionResult addCertificate(
        String beneficiaryAddress,
        String metadata,
        String ipfsCid
    ) throws Exception {
        
        // 1. Prepare contract function call
        InvokeHostFunctionOp operation = InvokeHostFunctionOp.builder()
            .function(InvokeHostFunctionOp.HostFunctionType.INVOKE_CONTRACT)
            .contractAddress(contractId)
            .functionName("add_certificate")
            .args(new ScVal[]{
                ScVal.fromAddress(Address.fromAccountId(beneficiaryAddress)),
                ScVal.fromString(metadata),
                ScVal.fromString(ipfsCid),
                ScVal.fromU64(System.currentTimeMillis() / 1000)
            })
            .build();
        
        // 2. Build transaction
        Transaction transaction = new TransactionBuilder(account)
            .addOperation(operation)
            .setNetworkPassphrase(Network.TESTNET)
            .setTimeout(30)
            .build();
        
        // 3. Sign transaction
        transaction.sign(serviceKeyPair);
        
        // 4. Submit via Soroban RPC
        SendTransactionResponse response = sorobanClient.sendTransaction(transaction);
        
        // 5. Wait for confirmation
        TransactionStatus status = waitForConfirmation(response.getHash());
        
        // 6. Parse events
        List<CertificateAddedEvent> events = parseEvents(status.getEvents());
        
        return TransactionResult.builder()
            .transactionHash(response.getHash())
            .certificateId(events.get(0).getCertificateId())
            .build();
    }
}
```

---

## Technology Stack Summary

### Frontend
- **Next.js 14** (React 18, TypeScript)
- **Tailwind CSS** (Styling)
- **React Query** (Data fetching)
- **Zustand** (State management)

### Backend
- **Spring Boot 3.1.5** (Java 21)
- **Spring Security** (JWT Authentication)
- **Spring Data JPA** (PostgreSQL)
- **MapStruct** (DTO Mapping)
- **WebFlux** (Reactive HTTP)

### Blockchain
- **Stellar Network** (Public Blockchain)
- **Soroban** (Smart Contract Platform)
- **LOAM SDK/CLI** (Development Tools)
- **Stellar Java SDK** (Integration)
- **Soroban RPC Client** (Contract Interaction)

### Storage
- **PostgreSQL 16** (Relational Database)
- **Redis 7** (Caching)
- **IPFS Cluster** (Distributed File Storage)

### Infrastructure
- **Docker Compose** (Containerization)
- **Nginx** (Load Balancer)
- **Prometheus + Grafana** (Monitoring)

---

## Security Architecture

```
┌─────────────────────────────────────────────────────────────────┐
│                      SECURITY LAYERS                             │
├─────────────────────────────────────────────────────────────────┤
│                                                                 │
│  1. Network Layer                                              │
│     - SSL/TLS Encryption                                        │
│     - VPN for Private Services                                 │
│     - Firewall Rules                                           │
│                                                                 │
│  2. Application Layer                                           │
│     - JWT Token Authentication                                 │
│     - Role-Based Access Control (RBAC)                         │
│     - Data Encryption at Rest (AES-256)                        │
│     - Input Validation & Sanitization                          │
│                                                                 │
│  3. Blockchain Layer                                           │
│     - Private Key Encryption (HSM/Vault)                       │
│     - Multi-signature Support                                   │
│     - Transaction Signing (Service Account)                     │
│                                                                 │
│  4. Data Layer                                                  │
│     - Encrypted Database Fields                                 │
│     - Tenant Isolation (Schema per Tenant)                      │
│     - Audit Logging                                            │
│                                                                 │
└─────────────────────────────────────────────────────────────────┘
```

---

## Scalability & Performance

- **Horizontal Scaling**: Multiple backend instances behind load balancer
- **Database**: Master-Replica setup for read scaling
- **Caching**: Redis cluster for hot data
- **CDN**: Static asset delivery
- **Async Processing**: RabbitMQ for blockchain operations
- **Connection Pooling**: HikariCP (50 connections per instance)

---

## Monitoring & Observability

- **Metrics**: Prometheus (application metrics, blockchain metrics)
- **Logging**: Centralized logging (ELK Stack)
- **Tracing**: Distributed tracing (Jaeger)
- **Alerts**: AlertManager for critical events
- **Dashboards**: Grafana for visualization

---

## Deployment Architecture

```
Production Environment:
├── Load Balancer (Nginx)
│   ├── Frontend Instances (3x)
│   └── Backend Instances (3x)
│       ├── PostgreSQL Master
│       ├── PostgreSQL Replica
│       ├── Redis Cluster
│       ├── IPFS Cluster (3 nodes)
│       └── Stellar Network Connection
│           ├── Soroban RPC (Testnet/Mainnet)
│           └── Horizon API
└── Monitoring Stack
    ├── Prometheus
    ├── Grafana
    └── AlertManager
```

---

## Integration Points with Stellar/LOAM

1. **Contract Deployment**: Using LOAM CLI to deploy CertificateRegistry contract
2. **Function Invocation**: Java SDK calling Soroban contract functions
3. **Event Listening**: WebSocket subscription to contract events
4. **Key Management**: Secure storage of service account keys
5. **Transaction Signing**: Automated signing for certificate creation
6. **Network Selection**: Testnet for development, Mainnet for production

---

## Stellar Soroban Transaction Flow (Detailed)

### Certificate Registration Process

```
┌─────────────────────────────────────────────────────────────────────┐
│                    CERTIFICATE REGISTRATION FLOW                    │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│  Step 1: User Action                                               │
│  ┌──────────────┐                                                  │
│  │  Certifier   │  Issues certificate via web interface           │
│  │  (Enterprise)│                                                  │
│  └──────┬───────┘                                                  │
│         │                                                           │
│         │ POST /api/documents                                       │
│         │ { metadata, file }                                        │
│         ▼                                                           │
│  ┌──────────────────────┐                                          │
│  │  Spring Boot Service │                                          │
│  │  DocumentController  │                                          │
│  └──────┬───────────────┘                                          │
│         │                                                           │
│         ├─► Upload file to IPFS                                     │
│         │   Returns: IPFS CID (QmXXX...)                           │
│         │                                                           │
│         ├─► Prepare Soroban Transaction                           │
│         │   {                                                       │
│         │     contract_id: "C...",                                  │
│         │     function: "add_certificate",                         │
│         │     args: [                                               │
│         │       beneficiary_address,                                │
│         │       metadata_json,                                     │
│         │       ipfs_cid                                            │
│         │     ]                                                     │
│         │   }                                                       │
│         │                                                           │
│         ▼                                                           │
│  ┌──────────────────────────────────┐                              │
│  │  StellarCertificateService       │                              │
│  │  (Java SDK Integration)           │                              │
│  ├──────────────────────────────────┤                              │
│  │                                   │                              │
│  │  1. Build InvokeHostFunctionOp    │                              │
│  │  2. Create Transaction            │                              │
│  │  3. Sign with Service Keypair     │                              │
│  │  4. Submit to Soroban RPC         │                              │
│  │                                   │                              │
│  └──────────────┬───────────────────┘                              │
│                 │                                                   │
│                 │ HTTP POST to Soroban RPC                         │
│                 │ {                                                 │
│                 │   "jsonrpc": "2.0",                              │
│                 │   "method": "sendTransaction",                   │
│                 │   "params": { transaction_xdr }                  │
│                 │ }                                                 │
│                 ▼                                                   │
│  ┌──────────────────────────────────┐                              │
│  │  Soroban RPC Server              │                              │
│  │  (Stellar Network)                │                              │
│  ├──────────────────────────────────┤                              │
│  │                                   │                              │
│  │  - Validates transaction          │                              │
│  │  - Executes contract function     │                              │
│  │  - Emits events                   │                              │
│  │  - Returns transaction hash       │                              │
│  │                                   │                              │
│  └──────────────┬───────────────────┘                              │
│                 │                                                   │
│                 │ Transaction Hash                                  │
│                 │ Status: SUCCESS                                   │
│                 │ Events: [CertificateAdded(...)]                  │
│                 ▼                                                   │
│  ┌──────────────────────────────────┐                              │
│  │  Event Processing                │                              │
│  ├──────────────────────────────────┤                              │
│  │                                   │                              │
│  │  Parse CertificateAdded event     │                              │
│  │  Extract:                         │                              │
│  │    - certificate_id               │                              │
│  │    - beneficiary_address          │                              │
│  │    - timestamp                    │                              │
│  │                                   │                              │
│  └──────────────┬───────────────────┘                              │
│                 │                                                   │
│                 │ Save to PostgreSQL                               │
│                 ▼                                                   │
│  ┌──────────────────────────────────┐                              │
│  │  Database Record                 │                              │
│  ├──────────────────────────────────┤                              │
│  │  {                                │                              │
│  │    id: 123,                       │                              │
│  │    ipfs_cid: "QmXXX...",         │                              │
│  │    onchain_hash: "0xABC...",     │                              │
│  │    cert_id: 456,                  │                              │
│  │    beneficiary_id: 789            │                              │
│  │  }                                │                              │
│  └──────────────────────────────────┘                              │
│                                                                     │
└─────────────────────────────────────────────────────────────────────┘
```

### Soroban Contract Interaction Diagram

```
┌─────────────────────────────────────────────────────────────────────┐
│              SOROBAN CONTRACT INTERACTION LAYER                    │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│  ┌─────────────────────────────────────────────────────────────┐  │
│  │  Java Backend (Spring Boot)                                  │  │
│  │                                                               │  │
│  │  StellarCertificateService                                    │  │
│  │  ├─► SorobanRpcClient (Java SDK)                            │  │
│  │  ├─► KeyPair (Service Account)                              │  │
│  │  └─► TransactionBuilder                                      │  │
│  └───────────────────┬─────────────────────────────────────────┘  │
│                       │                                               │
│                       │ 1. Build Transaction                         │
│                       │    - InvokeHostFunctionOp                    │
│                       │    - Contract Address                        │
│                       │    - Function Name & Args                    │
│                       │                                               │
│                       │ 2. Sign Transaction                          │
│                       │    - Service Keypair                         │
│                       │    - Network Passphrase                      │
│                       │                                               │
│                       │ 3. Submit via RPC                            │
│                       │    POST /sendTransaction                     │
│                       │                                               │
│                       ▼                                               │
│  ┌─────────────────────────────────────────────────────────────┐  │
│  │  Soroban RPC Server                                         │  │
│  │  (Stellar Network - Testnet/Mainnet)                       │  │
│  │                                                               │  │
│  │  - Receives XDR transaction                                  │  │
│  │  - Validates signature                                       │  │
│  │  - Simulates execution                                       │  │
│  │  - Submits to Stellar Core                                   │  │
│  └───────────────────┬─────────────────────────────────────────┘  │
│                     │                                               │
│                     │ Transaction in Stellar Ledger                 │
│                     │                                               │
│                     ▼                                               │
│  ┌─────────────────────────────────────────────────────────────┐  │
│  │  CertificateRegistry Contract                               │  │
│  │  (Deployed on Soroban)                                      │  │
│  │                                                               │  │
│  │  Storage:                                                    │  │
│  │  ├─► certificates: Map<u64, Certificate>                   │  │
│  │  ├─► beneficiary_index: Map<Address, Vec<u64>>              │  │
│  │  └─► revoked_certs: Set<u64>                                │  │
│  │                                                               │  │
│  │  Functions:                                                  │  │
│  │  ├─► add_certificate(...) → u64                              │  │
│  │  ├─► get_certificate(u64) → Certificate                     │  │
│  │  ├─► verify_certificate(u64, Bytes) → bool                  │  │
│  │  └─► revoke_certificate(u64, String) → ()                   │  │
│  │                                                               │  │
│  │  Events:                                                     │  │
│  │  ├─► CertificateAdded(cert_id, beneficiary, timestamp)     │  │
│  │  └─► CertificateRevoked(cert_id, reason)                   │  │
│  └─────────────────────────────────────────────────────────────┘  │
│                                                                     │
└─────────────────────────────────────────────────────────────────────┘
```

### Data Verification Flow

```
┌─────────────────────────────────────────────────────────────────────┐
│                    CERTIFICATE VERIFICATION FLOW                   │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│  Step 1: User Request                                               │
│  ┌──────────────┐                                                  │
│  │  Verifier    │  Wants to verify certificate authenticity       │
│  │  (Enterprise)│                                                  │
│  └──────┬───────┘                                                  │
│         │                                                           │
│         │ GET /api/documents/{id}/verify                           │
│         ▼                                                           │
│  ┌──────────────────────┐                                          │
│  │  Backend Service     │                                          │
│  │  DocumentController  │                                          │
│  └──────┬───────────────┘                                          │
│         │                                                           │
│         ├─► 1. Retrieve from Database                              │
│         │   - Get onchain_hash                                     │
│         │   - Get IPFS CID                                          │
│         │                                                           │
│         ├─► 2. Query Soroban Contract                              │
│         │   - Call get_certificate(cert_id)                        │
│         │   - Retrieve stored metadata                             │
│         │                                                           │
│         ├─► 3. Verify IPFS Content                                │
│         │   - Fetch file from IPFS                                 │
│         │   - Calculate hash                                        │
│         │                                                           │
│         ├─► 4. Compare Hashes                                     │
│         │   - On-chain hash vs IPFS hash                           │
│         │   - Metadata consistency                                 │
│         │                                                           │
│         └─► 5. Return Verification Result                          │
│             {                                                       │
│               verified: true,                                      │
│               onchain_hash: "0xABC...",                            │
│               ipfs_cid: "QmXXX...",                                │
│               contract_address: "C...",                            │
│               certificate_id: 456                                   │
│             }                                                       │
│                                                                     │
└─────────────────────────────────────────────────────────────────────┘
```

---

## Stellar Network Configuration

### Network Selection

```
┌─────────────────────────────────────────────────────────────────────┐
│                    STELLAR NETWORK CONFIGURATION                    │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│  Development Environment:                                          │
│  ┌─────────────────────────────────────────────────────────────┐  │
│  │  Stellar Testnet                                             │  │
│  │  - Network Passphrase: "Test SDF Network ; September 2015"   │  │
│  │  - Horizon URL: https://horizon-testnet.stellar.org         │  │
│  │  - Soroban RPC: https://soroban-testnet.stellar.org         │  │
│  │  - Free XLM for testing                                      │  │
│  └─────────────────────────────────────────────────────────────┘  │
│                                                                     │
│  Production Environment:                                            │
│  ┌─────────────────────────────────────────────────────────────┐  │
│  │  Stellar Mainnet                                             │  │
│  │  - Network Passphrase: "Public Global Stellar Network..."     │  │
│  │  - Horizon URL: https://horizon.stellar.org                 │  │
│  │  - Soroban RPC: https://soroban.stellar.org                 │  │
│  │  - Real XLM required                                         │  │
│  └─────────────────────────────────────────────────────────────┘  │
│                                                                     │
└─────────────────────────────────────────────────────────────────────┘
```

### Key Management Architecture

```
┌─────────────────────────────────────────────────────────────────────┐
│                      KEY MANAGEMENT SECURITY                        │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│  ┌─────────────────────────────────────────────────────────────┐  │
│  │  Service Account Keypair                                    │  │
│  │  (Stellar Account for Contract Operations)                  │  │
│  ├─────────────────────────────────────────────────────────────┤  │
│  │                                                               │  │
│  │  Storage Options:                                            │  │
│  │  ┌──────────────────┐  ┌──────────────────┐                 │  │
│  │  │  AWS Secrets     │  │  HashiCorp Vault │                 │  │
│  │  │  Manager         │  │                  │                 │  │
│  │  │                  │  │  - Encrypted     │                 │  │
│  │  │  - Encrypted     │  │  - Access Control│                 │  │
│  │  │  - IAM Policies  │  │  - Audit Logs   │                 │  │
│  │  └──────────────────┘  └──────────────────┘                 │  │
│  │                                                               │  │
│  │  Key Format:                                                 │  │
│  │  - Secret Seed: S... (56 chars)                              │  │
│  │  - Public Key: G... (56 chars)                              │  │
│  │  - Encrypted at rest (AES-256)                              │  │
│  │                                                               │  │
│  └─────────────────────────────────────────────────────────────┘  │
│                                                                     │
│  Access Control:                                                    │
│  - Only backend service can access                                 │
│  - Environment variable: WALLET_PRIVATE_KEY                         │
│  - Never exposed to frontend                                        │
│  - Rotated periodically                                             │
│                                                                     │
└─────────────────────────────────────────────────────────────────────┘
```

---

## Next Steps for Implementation

1. **Setup LOAM Environment**
   - Install LOAM CLI
   - Configure Stellar account
   - Deploy test contract

2. **Java SDK Integration**
   - Add Stellar Java SDK dependency
   - Implement SorobanRpcClient wrapper
   - Create CertificateService

3. **Contract Development**
   - Write Rust contract (CertificateRegistry)
   - Compile to WASM
   - Deploy via LOAM

4. **Testing**
   - Unit tests for contract interactions
   - Integration tests with testnet
   - End-to-end certificate flow

5. **Production Deployment**
   - Mainnet contract deployment
   - Key management setup
   - Monitoring integration

---

**Document Version**: 1.0  
**Last Updated**: 2024  
**Author**: ViePro Development Team
