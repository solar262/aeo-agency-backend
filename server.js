const express = require('express');
const path = require('path');
const cors = require('cors');
require('dotenv').config();

const app = express();
const PORT = process.env.PORT || 3000;

// Initialize Stripe (optional - add if you have key)
const stripe = process.env.STRIPE_SECRET_KEY
    ? require('stripe')(process.env.STRIPE_SECRET_KEY)
    : null;

// Middleware
app.use(cors());
app.use(express.json());

/**
 * AEO Agency Endpoints
 */

// Start a new campaign
app.post('/api/campaigns/start', async (req, res) => {
    const { niche, location, emailFrequency } = req.body;

    if (!niche || !location) {
        return res.status(400).json({ error: "Niche and location are required" });
    }

    try {
        const campaign = {
            id: `campaign-${Date.now()}`,
            niche,
            location,
            status: 'RUNNING',
            emailsSent: 0,
            leadsFound: 0,
            startedAt: new Date()
        };

        res.json({ success: true, campaign });
    } catch (error) {
        res.status(500).json({ error: error.message });
    }
});

// Get all campaigns
app.get('/api/campaigns', (req, res) => {
    const campaigns = [
        { id: 1, name: "Plumbers in NY", status: "Running", sent: 120, replies: 5 },
        { id: 2, name: "Dentists in LA", status: "Paused", sent: 45, replies: 1 },
    ];
    res.json(campaigns);
});

// Get all leads
app.get('/api/leads', (req, res) => {
    const leads = [
        { id: 1, company: "Joe's Plumbing", niche: "Plumber", city: "New York", status: "New", score: 85 },
        { id: 2, company: "Elite Dental", niche: "Dentist", city: "Los Angeles", status: "Contacted", score: 92 },
        { id: 3, company: "Tech Solutions", niche: "IT Support", city: "Austin", status: "Converted", score: 99 },
    ];
    res.json(leads);
});

// Get financial stats
app.get('/api/financials', (req, res) => {
    const stats = {
        totalRevenue: 40500,
        activeSubscriptions: 142,
        churnRate: 2.1,
        monthlyData: [
            { name: 'Jan', revenue: 4000 },
            { name: 'Feb', revenue: 3000 },
            { name: 'Mar', revenue: 5000 },
            { name: 'Apr', revenue: 7500 },
            { name: 'May', revenue: 9000 },
            { name: 'Jun', revenue: 12000 },
        ]
    };
    res.json(stats);
});

// Stripe webhook handler
app.post('/webhooks/stripe', express.raw({ type: 'application/json' }), async (req, res) => {
    const sig = req.headers['stripe-signature'];

    if (!stripe || !process.env.STRIPE_WEBHOOK_SECRET) {
        return res.status(400).send('Webhook not configured');
    }

    try {
        const event = stripe.webhooks.constructEvent(
            req.body,
            sig,
            process.env.STRIPE_WEBHOOK_SECRET
        );

        if (event.type === 'payment_intent.succeeded') {
            const paymentIntent = event.data.object;
            console.log('💰 Payment received:', paymentIntent.amount / 100);
            // TODO: Trigger fulfillment via orchestrator
        }

        res.json({ received: true });
    } catch (err) {
        console.error('Webhook error:', err.message);
        return res.status(400).send(`Webhook Error: ${err.message}`);
    }
});

// Health check
app.get('/health', (req, res) => {
    res.json({ status: 'healthy', timestamp: new Date().toISOString() });
});

// Start the server
app.listen(PORT, '0.0.0.0', () => {
    console.log('');
    console.log('🚀 AEO AGENCY API LIVE');
    console.log(`📡 Server: http://localhost:${PORT}`);
    console.log(`💰 Endpoints: /api/campaigns, /api/leads, /api/financials`);
    console.log('');
});
