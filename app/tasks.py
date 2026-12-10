"""In-memory task store and REST endpoints (PostgreSQL comes in TP5)."""

from itertools import count

from flask import Blueprint, abort, jsonify, request

bp = Blueprint("tasks", __name__, url_prefix="/tasks")
_tasks: dict[int, dict] = {}
_ids = count(1)


@bp.get("")
def list_tasks():
    # TODO 1 (Task 5, story #2, partner B): support ?done=true and ?done=false.
    #   * no "done" query parameter  -> return every task, as today
    #   * done=true  -> only the tasks whose "done" is True
    #   * done=false -> only the tasks whose "done" is False
    #   * any other value -> abort(400, description="done must be 'true' or 'false'")
    # The acceptance tests are in tests/test_filter.py; make them pass.
    return jsonify(list(_tasks.values()))


@bp.post("")
def create_task():
    payload = request.get_json(silent=True) or {}
    title = str(payload.get("title", "")).strip()
    if not title:
        abort(400, description="title is required")
    task = {"id": next(_ids), "title": title, "done": False}
    _tasks[task["id"]] = task
    return jsonify(task), 201


@bp.patch("/<int:task_id>/complete")
def complete_task(task_id: int):
    task = _tasks.get(task_id) or abort(404)
    task["done"] = True
    return jsonify(task)


# TODO 2 (Task 5, story #1, partner A): DELETE /tasks/<id>
#   * the task exists  -> remove it and answer 204 with an empty body
#   * it does not      -> abort(404, description=f"task {task_id} not found")
# Use @bp.delete("/<int:task_id>"). The acceptance tests are in
# tests/test_delete.py; make them pass.
