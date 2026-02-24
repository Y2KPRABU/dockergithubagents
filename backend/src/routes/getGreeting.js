const GREETING = 'Hello sundar Add Items !';

module.exports = async (req, res) => {
    res.send({
        greeting: GREETING,
    });
};
