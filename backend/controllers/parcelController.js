const { v4: uuidv4 } = require('uuid');
const supabase = require('../config/supabase');

exports.getAllParcels = async (req, res) => {
    try {
        const { data, error } = await supabase
            .from('parcels')
            .select('*')
            .order('created_at', { ascending: false });

        if (error) throw error;

        // Convert snake_case to camelCase for Flutter
        const parcels = (data || []).map(parcel => ({
            id: parcel.id,
            senderName: parcel.sender_name,
            senderPhone: parcel.sender_phone,
            receiverName: parcel.receiver_name,
            receiverPhone: parcel.receiver_phone,
            destination: parcel.destination,
            status: parcel.status,
            createdAt: parcel.created_at,
            price: parcel.price || 0,
            isPaid: parcel.is_paid || false,
        }));

        res.json(parcels);
    } catch (error) {
        console.error('Error fetching parcels:', error);
        res.status(500).json({ message: 'Error fetching parcels', error: error.message });
    }
};

exports.createParcel = async (req, res) => {
    try {
        const { senderName, senderPhone, receiverName, receiverPhone, destination, price, isPaid } = req.body;

        if (!senderName || !receiverName || !destination) {
            return res.status(400).json({ message: 'Missing required fields' });
        }

        const newParcel = {
            id: uuidv4(),
            sender_name: senderName,
            sender_phone: senderPhone,
            receiver_name: receiverName,
            receiver_phone: receiverPhone,
            destination: destination,
            status: 'created',
            created_at: new Date().toISOString(),
            price: price || 0,
            is_paid: isPaid || false,
        };

        const { data, error } = await supabase
            .from('parcels')
            .insert(newParcel)
            .select()
            .single();

        if (error) throw error;

        // Convert snake_case to camelCase for response
        const response = {
            id: data.id,
            senderName: data.sender_name,
            senderPhone: data.sender_phone,
            receiverName: data.receiver_name,
            receiverPhone: data.receiver_phone,
            destination: data.destination,
            status: data.status,
            createdAt: data.created_at,
            price: data.price,
            isPaid: data.is_paid,
        };

        res.status(201).json(response);
    } catch (error) {
        console.error('Error creating parcel:', error);
        res.status(500).json({ message: 'Error creating parcel', error: error.message });
    }
};

exports.updateParcelStatus = async (req, res) => {
    try {
        const { id } = req.params;
        const { status } = req.body;

        const { data, error } = await supabase
            .from('parcels')
            .update({ status })
            .eq('id', id)
            .select()
            .single();

        if (error) {
            if (error.code === 'PGRST116') {
                return res.status(404).json({ message: 'Parcel not found' });
            }
            throw error;
        }

        // Convert snake_case to camelCase for response
        const response = {
            id: data.id,
            senderName: data.sender_name,
            senderPhone: data.sender_phone,
            receiverName: data.receiver_name,
            receiverPhone: data.receiver_phone,
            destination: data.destination,
            status: data.status,
            createdAt: data.created_at,
            price: data.price || 0,
            isPaid: data.is_paid || false,
        };

        res.json(response);
    } catch (error) {
        console.error('Error updating parcel status:', error);
        res.status(500).json({ message: 'Error updating parcel status', error: error.message });
    }
};
