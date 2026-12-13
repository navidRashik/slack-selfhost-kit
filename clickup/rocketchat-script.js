/* Rocket.Chat incoming webhook script for a ClickUp "Call webhook" automation.
   Set SECRET to a random value and send it from ClickUp as header X-Hook-Secret.
   Posts only the task name and link. */
class Script {
  process_incoming_request({ request }) {
    const SECRET = '__HOOK_SECRET__';
    if (request.headers['x-hook-secret'] !== SECRET) {
      return { error: { success: false, message: 'bad secret' } };
    }
    const task = (request.content && request.content.payload) || {};
    const id = String(task.id || '').replace(/[^A-Za-z0-9-]/g, '');
    if (!id) {
      return { error: { success: false, message: 'no task id' } };
    }
    const name = String(task.name || 'Task').replace(/\s+/g, ' ')
      .replace(/\b(?:https?:\/\/|www\.)\S+/gi, '[link]').replace(/[\[\]()<>@*_`~|]/g, ' ').slice(0, 200);
    return { content: { text: `ClickUp: ${name}\nhttps://app.clickup.com/t/${id}` } };
  }
}
