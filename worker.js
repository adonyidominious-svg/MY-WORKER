export default {
  async fetch(request, env, ctx) {
    const url = new URL(request.url);

    if (url.pathname === "/health") {
      return Response.json({
        ok: true,
        service: "MY-WORKER",
        state: "GREEN",
        mode: "elara_external_worker_candidate"
      });
    }

    if (url.pathname === "/status") {
      return Response.json({
        ok: true,
        service: "MY-WORKER",
        federation: "candidate",
        execution: "edge_worker",
        governance: "advisory_only"
      });
    }

    return Response.json({
      ok: true,
      service: "MY-WORKER",
      message: "ELARA worker scaffold active"
    });
  }
};
