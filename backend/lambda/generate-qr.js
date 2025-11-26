const { DynamoDBClient } = require('@aws-sdk/client-dynamodb');
const { DynamoDBDocumentClient, PutCommand } = require('@aws-sdk/lib-dynamodb');
const { randomUUID } = require('crypto');
const crypto = require('crypto');

const client = new DynamoDBClient({});
const dynamodb = DynamoDBDocumentClient.from(client);
const TABLE_NAME = process.env.TABLE_NAME || 'qr-codes';
const ENCRYPTION_KEY = process.env.ENCRYPTION_KEY || 'MySecretEncryptionKey123456789012';

function encrypt(text) {
    const iv = crypto.randomBytes(16);
    const cipher = crypto.createCipheriv('aes-256-cbc', Buffer.from(ENCRYPTION_KEY.slice(0, 32)), iv);
    let encrypted = cipher.update(text, 'utf8', 'hex');
    encrypted += cipher.final('hex');
    return iv.toString('hex') + ':' + encrypted;
}

exports.handler = async (event) => {
    const headers = {
        'Content-Type': 'application/json',
        'Access-Control-Allow-Origin': '*',
        'Access-Control-Allow-Methods': 'POST, OPTIONS',
        'Access-Control-Allow-Headers': 'Content-Type',
    };

    if (event.httpMethod === 'OPTIONS') {
        return { statusCode: 200, headers, body: '' };
    }

    try {
        const { manufacturer, manufacturingDate, expiryDate, facility } = JSON.parse(event.body);

        if (!manufacturer || !manufacturingDate || !expiryDate || !facility) {
            return {
                statusCode: 400,
                headers,
                body: JSON.stringify({ error: 'Missing required fields' }),
            };
        }

        const id = randomUUID();
        const alternateId = randomUUID();
        const createdAt = new Date().toISOString();
        const encryptedId = encrypt(id);

        const item = {
            id,
            alternateId,
            manufacturer,
            manufacturingDate,
            expiryDate,
            facility,
            createdAt,
            scanCount: 0,
            isScanned: false,
        };

        await dynamodb.send(new PutCommand({
            TableName: TABLE_NAME,
            Item: item,
        }));

        return {
            statusCode: 200,
            headers,
            body: JSON.stringify({ id: encryptedId, message: 'QR code generated successfully' }),
        };
    } catch (error) {
        console.error('Error:', error);
        return {
            statusCode: 500,
            headers,
            body: JSON.stringify({ error: 'Internal server error' }),
        };
    }
};