const { DynamoDBClient } = require('@aws-sdk/client-dynamodb');
const { DynamoDBDocumentClient, GetCommand, UpdateCommand } = require('@aws-sdk/lib-dynamodb');
const crypto = require('crypto');

const client = new DynamoDBClient({});
const dynamodb = DynamoDBDocumentClient.from(client);
const TABLE_NAME = process.env.TABLE_NAME || 'qr-codes';
const ENCRYPTION_KEY = process.env.ENCRYPTION_KEY || 'MySecretEncryptionKey123456789012';

function decrypt(text) {
    try {
        console.log('Attempting to decrypt:', text);
        const parts = text.split(':');
        console.log('Split parts:', parts);
        
        if (parts.length < 2) {
            console.error('Invalid encrypted text format - missing colon separator');
            return null;
        }
        
        const iv = Buffer.from(parts.shift(), 'hex');
        const encryptedText = parts.join(':');
        console.log('IV length:', iv.length, 'Encrypted text length:', encryptedText.length);
        
        const decipher = crypto.createDecipheriv('aes-256-cbc', Buffer.from(ENCRYPTION_KEY.slice(0, 32)), iv);
        let decrypted = decipher.update(encryptedText, 'hex', 'utf8');
        decrypted += decipher.final('utf8');
        console.log('Successfully decrypted to:', decrypted);
        return decrypted;
    } catch (error) {
        console.error('Decryption error:', error.message);
        console.error('Input text:', text);
        return null;
    }
}

exports.handler = async (event) => {
    const headers = {
        'Content-Type': 'application/json',
        'Access-Control-Allow-Origin': '*',
        'Access-Control-Allow-Methods': 'GET, OPTIONS',
        'Access-Control-Allow-Headers': 'Content-Type',
    };

    if (event.httpMethod === 'OPTIONS') {
        return { statusCode: 200, headers, body: '' };
    }

    try {
        let encryptedQrId = event.pathParameters?.id;
        console.log('Received encrypted QR ID:', encryptedQrId);

        if (!encryptedQrId) {
            return {
                statusCode: 400,
                headers,
                body: JSON.stringify({ error: 'QR ID is required' }),
            };
        }

        // URL decode the encrypted QR ID in case it was encoded
        encryptedQrId = decodeURIComponent(encryptedQrId);
        console.log('URL decoded encrypted QR ID:', encryptedQrId);

        const qrId = decrypt(encryptedQrId);
        console.log('Decrypted QR ID:', qrId);
        
        if (!qrId) {
            console.log('Decryption failed for:', encryptedQrId);
            return {
                statusCode: 404,
                headers,
                body: JSON.stringify({ valid: false, message: 'Invalid QR code format' }),
            };
        }

        console.log('Looking up QR ID in DynamoDB:', qrId);
        const result = await dynamodb.send(new GetCommand({
            TableName: TABLE_NAME,
            Key: { id: qrId },
        }));
        
        console.log('DynamoDB result:', result);

        if (!result.Item) {
            console.log('No item found in DynamoDB for ID:', qrId);
            return {
                statusCode: 404,
                headers,
                body: JSON.stringify({ valid: false, message: 'QR code not found' }),
            };
        }

        // Try to update scan count and isScanned flag (gracefully handle permission errors)
        let updatedItem = result.Item;
        try {
            await dynamodb.send(new UpdateCommand({
                TableName: TABLE_NAME,
                Key: { id: qrId },
                UpdateExpression: 'SET scanCount = if_not_exists(scanCount, :zero) + :inc, isScanned = :true',
                ExpressionAttributeValues: {
                    ':zero': 0,
                    ':inc': 1,
                    ':true': true,
                },
            }));
            
            // Return updated data if update succeeded
            updatedItem = {
                ...result.Item,
                scanCount: (result.Item.scanCount || 0) + 1,
                isScanned: true,
            };
            console.log('Successfully updated scan count');
        } catch (updateError) {
            console.warn('Failed to update scan count (permission issue):', updateError.message);
            // Continue with original data if update fails
        }

        return {
            statusCode: 200,
            headers,
            body: JSON.stringify({
                valid: true,
                data: updatedItem,
                message: 'QR code is valid',
            }),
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