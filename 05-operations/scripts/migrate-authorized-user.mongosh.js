// Copy one explicitly authorized user and their active membership between isolated databases.
// Environment variables carry URIs; never log them or credential material.
// Default is read-only. Set MIGRATION_APPLY=1 only after reviewing the dry run.
const required = ['SOURCE_URI','SOURCE_DB','TARGET_URI','TARGET_DB','SOURCE_TENANT','TARGET_TENANT','USER_EMAIL','EXPECTED_TARGET_LEGAL_NAME'];
for (const key of required) if (!process.env[key]) throw new Error(`Missing ${key}`);
const source = new Mongo(process.env.SOURCE_URI).getDB(process.env.SOURCE_DB);
const targetConnection = new Mongo(process.env.TARGET_URI);
const target = targetConnection.getDB(process.env.TARGET_DB);
const email = process.env.USER_EMAIL.trim().toLowerCase();
const userMatches = source.users.find({ email }).limit(2).toArray();
if (userMatches.length !== 1) throw new Error('Source email must match exactly one user');
const user = userMatches[0];
if (!user.active || typeof user.passwordHash !== 'string' || !user.passwordHash) throw new Error('Source user must be active with a password');
const memberships = source.memberships.find({ userId: String(user._id), tenantId: process.env.SOURCE_TENANT, status: 'Active' }).limit(2).toArray();
if (memberships.length !== 1 || memberships[0].role !== 'Administrator') throw new Error('Source must have one active administrator membership');
if (!user.tenantAccess || user.tenantAccess.tenantId !== process.env.SOURCE_TENANT || user.tenantAccess.membershipId !== String(memberships[0]._id)) throw new Error('Source projection does not match membership');
const tenant = target.tenants.findOne({ _id: new ObjectId(process.env.TARGET_TENANT) });
if (!tenant || tenant.legalName !== process.env.EXPECTED_TARGET_LEGAL_NAME || !tenant.trialStartsAtUtc || !tenant.trialEndsAtUtc) throw new Error('Target tenant identity or trial dates mismatch');
const existing = target.users.find({ email }).limit(2).toArray();
if (existing.length) throw new Error('Target email already exists; no update attempted');
const userId = new ObjectId();
const membershipId = new ObjectId();
const now = new Date();
const newUser = { _id:userId, email:user.email, fullName:user.fullName, role:user.role, department:user.department, phone:user.phone, accessLevel:'Administrador', active:true, passwordHash:user.passwordHash, createdAt:now, tenantAccess:{ tenantId:process.env.TARGET_TENANT, membershipId:String(membershipId), role:'Administrator', status:'Active', trialStartsAtUtc:tenant.trialStartsAtUtc, trialEndsAtUtc:tenant.trialEndsAtUtc } };
const newMembership = { _id:membershipId, tenantId:process.env.TARGET_TENANT, userId:String(userId), role:'Administrator', status:'Active', createdAtUtc:now, updatedAtUtc:now };
if (process.env.MIGRATION_APPLY !== '1') { print(JSON.stringify({mode:'dry-run',sourceDb:process.env.SOURCE_DB,targetDb:process.env.TARGET_DB,targetTenant:String(tenant._id),role:newMembership.role,usersToInsert:1,membershipsToInsert:1})); quit(0); }
const session = targetConnection.startSession();
try {
 const d = session.getDatabase(process.env.TARGET_DB);
 session.withTransaction(() => {
  if (d.users.countDocuments({ email }) !== 0) throw new Error('Target email appeared after preflight');
  if (!d.tenants.findOne({_id:tenant._id,legalName:process.env.EXPECTED_TARGET_LEGAL_NAME})) throw new Error('Target tenant changed');
  d.users.insertOne(newUser);
  d.memberships.insertOne(newMembership);
 });
 print(JSON.stringify({mode:'applied',userId:String(userId),membershipId:String(membershipId),targetTenant:String(tenant._id)}));
} finally { session.endSession(); }
