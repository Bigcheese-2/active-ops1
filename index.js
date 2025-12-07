const express = require('express');
const app = express();
const port = 8080; 

app.get('/', (req, res) => {
    res.json({
        message: "Automate all the things now now fast!",
        timestamp: Math.floor(Date.now() / 1000)
    });
});

app.listen(port, () => {
    console.log(`Active Tech App listening on port ${port}`);
});