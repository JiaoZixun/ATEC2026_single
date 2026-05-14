try:
    from .solution_act import AlgSolution
except ImportError:
    # Online submission runs solution.py as a top-level module.
    from solution_act import AlgSolution
