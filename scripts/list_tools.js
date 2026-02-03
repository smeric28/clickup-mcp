import { MCP } from "../src/mcp.js";
async function main() {
    try {
        const mcp = new MCP();
        console.log("Fetching available tools...");
        const tools = await mcp.getAvailableTools();
        console.log(JSON.stringify(tools, null, 2));
    }
    catch (error) {
        console.error("Error:", error);
    }
}
main();
//# sourceMappingURL=list_tools.js.map