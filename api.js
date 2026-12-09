// In your dashboard JavaScript
const GITHUB_TOKEN = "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";
const REPO = "nkosane63.github.io";
const DATA_FILE = "data.json";

async function saveToGitHub(data) {
    const response = await fetch(`https://api.github.com/repos/${REPO}/contents/${DATA_FILE}`, {
        method: 'PUT',
        headers: {
            'Authorization': `token ${GITHUB_TOKEN}`,
            'Content-Type': 'application/json'
        },
        body: JSON.stringify({
            message: 'Update infection data',
            content: btoa(JSON.stringify(data, null, 2)),
            sha: await getFileSHA()
        })
    });
    return response.json();
}
